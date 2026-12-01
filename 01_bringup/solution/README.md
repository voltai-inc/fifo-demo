# Step 1: reference result

[`config_rtl/sync_fifo/`](config_rtl/sync_fifo/) is a bench as
`/voltai-setup` builds it. Yours will differ in comments and maybe in cover
names. What matters is the same decisions and the same smoke-run result.

| File | Decides |
|---|---|
| `project.bl` | top `sync_fifo`, at its default parameters (`DATA_W=8`, `DEPTH=8`): a real configuration, so nothing is pinned |
| `files.fl` | the DUT and the checker. No packages, no `include, no library path needed |
| `directives.txt` | `clock clk` (every `always_ff` uses `posedge clk`); `reset rst_n -active 0` (the RTL resets on `negedge rst_n` / `if (!rst_n)`, not because of the `_n`) |
| `sync_fifo_checker.sv` | two covers per output port (`in_ready`, `out_valid`, `out_data`): nonzero, and toggles. Covers only, no assertions |

## The smoke run

```text
Verdicts: COVERED 6
  • cov_in_ready_nonzero@0    • cov_out_data_nonzero@0
  • cov_out_valid_nonzero@1   • cov_out_valid_toggle@1
  • cov_out_data_toggle@0     • cov_in_ready_toggle@8
```

All six covered: reset releases, the clock is right, and every output cone is
alive.

## Answers

- **`cov_in_ready_toggle` at cycle 8.** `in_ready` is high until the FIFO is
  full and nothing is popped. Eight pushes on cycles 0 to 7 fill it, so cycle
  8 is the first where it can drop.
- **`cov_out_data_nonzero` at cycle 0.** `out_data` is `mem[rptr]`, and the
  storage has no reset, so before the first push it holds whatever the array
  started with. Not a bug: the spec only promises `out_data` while
  `out_valid` is high. It is a reminder that a check on `out_data` must be
  qualified by `out_valid`, which step 2's checker does.
- **What next.** Covers show the bench is wired. They verify nothing. The
  next step is real properties (flow control, data integrity), which is
  step 2.
