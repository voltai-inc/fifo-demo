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
