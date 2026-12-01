// Black-box checker for sync_fifo: it reads only the FIFO's ports.
//
// It keeps a small reference model of its own (how many items the FIFO
// should hold, occ) and checks the design's outputs against it, plus an
// end-to-end check that items come out in order and unchanged. Because it
// never looks inside, the same checker works on any FIFO with these ports.

module sync_fifo_checker #(
    parameter int DATA_W = 8,
    parameter int DEPTH  = 8
) (
    input logic              clk,
    input logic              rst_n,
    input logic              in_valid,
    input logic              in_ready,
    input logic [DATA_W-1:0] in_data,
    input logic              out_valid,
    input logic              out_ready,
    input logic [DATA_W-1:0] out_data
);

    localparam int CNT_W = $clog2(DEPTH + 1);

    default clocking @(posedge clk); endclocking
    default disable iff (!rst_n);

    wire push = in_valid  && in_ready;
    wire pop  = out_valid && out_ready;

    // ---------------------------------------------------------------------
    // Reference model: the number of items the FIFO should hold.
    // ---------------------------------------------------------------------
    logic [CNT_W-1:0] occ;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)            occ <= '0;
        else if (push && !pop) occ <= occ + 1'b1;
        else if (pop && !push) occ <= occ - 1'b1;
    end

    // ---------------------------------------------------------------------
    // Flow control
    // ---------------------------------------------------------------------

    // The FIFO offers data exactly when it holds some.
    ast_out_valid: assert property (out_valid == (occ != 0));

    // The FIFO accepts data when it has room, or when it is full and an item
    // leaves on the same cycle.
    ast_in_ready: assert property (in_ready == ((occ < DEPTH) || out_ready));

    // A push with no pop never takes the FIFO past DEPTH items.
    ast_no_overflow: assert property (push && !pop |-> occ < DEPTH);

    // While the consumer stalls, the item on offer stays on offer, unchanged.
    ast_out_stable: assert property (
        out_valid && !out_ready |=> out_valid && $stable(out_data));

    // ---------------------------------------------------------------------
    // Data integrity: every item comes out unchanged and in order.
    //
    // Watching one item is enough, if the item is arbitrary. pick_this is
    // left undriven, so the tool treats it as a free input: it may choose to
    // watch any push of any trace. The checker records the item, counts how
    // many items are ahead of it, and when that count reaches zero, checks
    // the item on the output is the recorded one.
    // ---------------------------------------------------------------------
    wire pick_this;  // undriven on purpose: the tool chooses its value

    logic              tracking;      // an item is being watched
    logic [DATA_W-1:0] tracked_data;  // its value
    logic [CNT_W-1:0]  ahead;         // items still in front of it

    wire pick = push && pick_this && !tracking;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tracking <= 1'b0;
        end else if (pick) begin
            tracking     <= 1'b1;
            tracked_data <= in_data;
            ahead        <= occ - pop;  // a same-cycle pop removes one in front
        end else if (tracking && pop) begin
            if (ahead == 0) tracking <= 1'b0;  // the watched item just left
            else            ahead    <= ahead - 1'b1;
        end
    end

    ast_data_integrity: assert property (
        tracking && ahead == 0 && pop |-> out_data == tracked_data);

    // The watched item can get all the way through (rules out a check that
    // passes only because it never triggers).
    cov_item_delivered: cover property (tracking && ahead == 0 && pop);


    // ---------------------------------------------------------------------
    // Strengthening lemmas (step 4)
    //
    // The checks above are true, but not inductive: k-induction starts from
    // ANY state that satisfies them, including states reset can never
    // reach (say, the design's count disagreeing with occ). Each lemma below
    // rules out one family of those unreachable states. Under --prove the
    // whole set is assumed at cycle T and each member must hold at T+1.
    //
    // Unlike the checks above, the lemmas are white-box: they tie the
    // checker's model to the design's pointers, count and storage.
    // ---------------------------------------------------------------------
    localparam int PTR_W = $clog2(DEPTH);

    // The model never holds more than DEPTH items.
    ast_LEM_occ_range: assert property (occ <= DEPTH);

    // The design's count agrees with the model. bitlevel proves this one by
    // itself (its latch_sweep finds count and occ equal and merges them), so
    // the proof closes without it; it stays because the argument for
    // ast_LEM_tracked_slot uses it, and a tool without that sweep needs it.
    ast_LEM_count_is_occ: assert property (sync_fifo.count == occ);

    // The write pointer is count slots past the read pointer (mod DEPTH).
    ast_LEM_ptr_geometry: assert property (
        sync_fifo.wptr == PTR_W'(sync_fifo.rptr + sync_fifo.count));

    // The watched item is still inside the FIFO: fewer items ahead of it
    // than the FIFO holds.
    ast_LEM_ahead_in_fifo: assert property (tracking |-> ahead < occ);

    // The watched item sits in storage `ahead` slots past the read pointer,
    // unchanged. This is the fact the data check needs; the three above
    // exist so that this one is inductive.
    ast_LEM_tracked_slot: assert property (
        tracking |-> sync_fifo.mem[PTR_W'(sync_fifo.rptr + ahead)] == tracked_data);

endmodule

bind sync_fifo sync_fifo_checker #(.DATA_W(DATA_W), .DEPTH(DEPTH)) checker_inst (
    .clk      (clk),
    .rst_n    (rst_n),
    .in_valid (in_valid),
    .in_ready (in_ready),
    .in_data  (in_data),
    .out_valid(out_valid),
    .out_ready(out_ready),
    .out_data (out_data)
);
