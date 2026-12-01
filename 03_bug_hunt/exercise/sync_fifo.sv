// sync_fifo, step 3 copy: this one has a bug to find.
//
// Single-clock FIFO with valid/ready handshakes on both sides.
//
// Behaviour (the spec every step of the demo checks against):
//   * Push: an item is accepted on a cycle where in_valid && in_ready.
//   * Pop:  an item leaves on a cycle where out_valid && out_ready.
//   * out_data shows the oldest item in the FIFO whenever out_valid is high
//     (first-word fall-through: no read latency).
//   * in_ready is high when the FIFO has room, and also when it is full and
//     the consumer is popping this cycle (full-throughput pass-through).
//   * out_valid is high exactly when the FIFO holds at least one item.
//   * Items leave in the order they arrived, unchanged.
//
// DEPTH must be a power of two, so the pointers wrap by overflowing.

module sync_fifo #(
    parameter int DATA_W = 8,
    parameter int DEPTH  = 8
) (
    input  logic              clk,
    input  logic              rst_n,

    // Producer side
    input  logic              in_valid,
    output logic              in_ready,
    input  logic [DATA_W-1:0] in_data,

    // Consumer side
    output logic              out_valid,
    input  logic              out_ready,
    output logic [DATA_W-1:0] out_data
);

    localparam int PTR_W = $clog2(DEPTH);
    localparam int CNT_W = $clog2(DEPTH + 1);

    logic [DATA_W-1:0] mem [DEPTH];
    logic [PTR_W-1:0]  wptr;   // next slot to write
    logic [PTR_W-1:0]  rptr;   // slot holding the oldest item
    logic [CNT_W-1:0]  count;  // number of items held

    wire full  = (count == CNT_W'(DEPTH));
    wire empty = (count == '0);

    assign out_valid = !empty;
    assign in_ready  = !full || out_ready;
    assign out_data  = mem[rptr];

    wire push = in_valid  && in_ready;
    wire pop  = out_valid && out_ready;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wptr  <= '0;
            rptr  <= '0;
            count <= '0;
        end else begin
            if (push) wptr <= wptr + 1'b1;
            if (pop)  rptr <= rptr + 1'b1;
            case ({push, pop})
                2'b10:   count <= count + 1'b1;
                2'b01:   count <= count - 1'b1;
                default: count <= count;
            endcase
        end
    end

    // Storage has no reset: only slots holding items are ever read. A full
    // FIFO has no free slot, so it is not written.
    always_ff @(posedge clk) begin
        if (in_valid && !full) mem[wptr] <= in_data;
    end

endmodule
