// sync_fifo_checker.sv — output-port covers for sync_fifo. This checker
// asserts NOTHING: every property is a question ("can this happen?"). Read
// the run:
//   covered      that output cone is alive; reset releases; clocks are right
//   uncovered    not reached within the depth explored — deeper, or rare
//   uncoverable  PROVABLY dead — over-constraint, tied-off parameter, or a bug
// Replace with real properties once the bench loads; keep the covers as a
// liveness sanity net.

module sync_fifo_checker #(
    parameter int DATA_W = 8,                    // the DUT's parameter list, verbatim
    parameter int DEPTH  = 8
) (
    input logic              clk,
    input logic              rst_n,
    input logic              in_ready,           // one input per DUT OUTPUT,
    input logic              out_valid,          // same type text as the DUT
    input logic [DATA_W-1:0] out_data
);
    cov_in_ready_nonzero:  cover property (@(posedge clk) disable iff (!rst_n) in_ready != '0);
    cov_in_ready_toggle:   cover property (@(posedge clk) disable iff (!rst_n) $changed(in_ready));
    cov_out_valid_nonzero: cover property (@(posedge clk) disable iff (!rst_n) out_valid != '0);
    cov_out_valid_toggle:  cover property (@(posedge clk) disable iff (!rst_n) $changed(out_valid));
    cov_out_data_nonzero:  cover property (@(posedge clk) disable iff (!rst_n) out_data != '0);
    cov_out_data_toggle:   cover property (@(posedge clk) disable iff (!rst_n) $changed(out_data));
endmodule

// Module-type bind: one checker in every instance of sync_fifo. Every
// parameter is passed by name so the port types match; `.*` connects each
// port to the DUT signal of the same name.
bind sync_fifo sync_fifo_checker #(.DATA_W(DATA_W), .DEPTH(DEPTH)) checker_inst (.*);
