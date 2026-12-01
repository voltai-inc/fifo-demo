# Step 2: expected result

The step 2 bench proves all five assertions in about 3 seconds:

```text
Verdicts: PASS 5 · COVERED 1
  • ast_no_overflow     via ic3   (vacuity@0 via bmc)
  • ast_in_ready        via cic3  (vacuity@0 via bmc)
  • ast_out_stable      via ic3   (vacuity@2 via bmc)
  • ast_out_valid       via ic3   (vacuity@0 via bmc)
  • ast_data_integrity  via ic3   (vacuity@1 via bmc)
  • cov_item_delivered@1 covered
```

| Assertion | Says |
|---|---|
| `ast_out_valid` | the FIFO offers data exactly when the model says it holds some |
| `ast_in_ready` | it accepts data when it has room, or when it is full and an item leaves on the same cycle |
| `ast_no_overflow` | a push with no pop never takes it past `DEPTH` items |
| `ast_out_stable` | while the consumer stalls, the item on offer stays on offer, unchanged |
| `ast_data_integrity` | every item comes out unchanged and in order |

## Answers

- **`pass` means proven for every trace of any length**, not "no failure
  found". IC3 builds an invariant that holds in every reachable state.
- **One watched item covers them all.** `pick_this` is undriven, so bitlevel
  treats it as a free input: the proof must hold whichever push it picks, on
  every trace. The checker records that item and counts the items ahead of
  it. When the count reaches zero, the next pop must deliver it. If any item
  could ever come out wrong, some choice of `pick_this` would expose it.
- **Vacuity.** A pass on `a |-> b` is empty if `a` never happens. The run also
  finds a trace where each check's condition holds (`vacuity@N`: at cycle N).
  For `ast_out_stable` that is cycle 2: push at 0, stall at 1, and `|=>` looks
  one cycle on.
- **The added check.** One way to write it:

  ```systemverilog
  ast_fall_through: assert property (
      push && !out_valid |=> out_valid && out_data == $past(in_data));
  ```

  It is proven in about a second (`vacuity@1`: push into the empty FIFO at
  0, on offer at 1). It is new: `ast_data_integrity` says the right item
  comes out, in order, but not *when* it is first on offer, and
  `ast_out_valid` says only that something is on offer. Neither rules out a
  FIFO that adds a cycle of read latency.
- **Against simulation.** A simulation checks the traces its stimulus
  produces. This proof covers every input sequence, so there is no coverage
  question left for these checks.
