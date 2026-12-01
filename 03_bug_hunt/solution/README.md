# Step 3 answers

## The bug

The storage write was gated on "not full" instead of on an accepted push:

```diff
     always_ff @(posedge clk) begin
-        if (in_valid && !full) mem[wptr] <= in_data;
+        if (push) mem[wptr] <= in_data;
     end
```

"Don't write a full FIFO" sounds safe, but this FIFO accepts a push while full
when an item leaves on the same cycle (the pass-through case in the spec).
On that cycle the push is accepted: `wptr` and `count` move as for any push,
but the data is never stored. The slot keeps the item that was just popped.

## The trace

| Letter | What happens |
|---|---|
| L1 to L8 | eight pushes with no pops fill the FIFO (`count` 1 to 8, `wptr` back to 0) |
| L9 | `full`, and `out_ready` goes high: a pop and a push on the same cycle. The checker picks the pushed item (`in_data` = 1) and records it. `wptr` has wrapped to 0 (the delta shows `x` there: with the write blocked, its value doesn't matter). `mem[0]` is **not** written: its row never changes |
| L10 to L16 | seven more pops. `ahead` counts down from 7 to 1 |
| L17 | `rptr` is back at 0 and `ahead` is 0: the watched item should leave now. `out_data` = `mem[0]` = 0, but the checker recorded 1. **Fail** |

**Why only `ast_data_integrity` catches it:** the pointers and the count are
right, so `in_ready`, `out_valid` and the item count all look correct from
outside. Only an end-to-end check of the data notices that the item that came
out isn't the one that went in.

**Why simulation can miss it:** the test must fill the FIFO exactly, then push
and pop on the same cycle while it is full, then drain the FIFO down to that
item and check its value. Formal found it in about a second, because bmc tries
every input sequence up to each depth. The trace is about `2 × DEPTH` cycles
long (fill, then drain), so at `DEPTH=64` it would be about 130 cycles. That
is one reason benches hunt bugs at small parameters: the logic is the same,
and the traces are shorter.

The solution bench runs the same checker on the fixed design, `rtl/sync_fifo.sv`: `PASS 5 · COVERED 1`.
