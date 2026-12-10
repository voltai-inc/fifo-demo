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
- **Against simulation.** A simulation checks the traces its stimulus
  produces. This proof covers every input sequence, so there is no coverage
  question left for these checks.

## Bonus: liveness

Two liveness properties fit the spec:

```systemverilog
// A waiting producer is eventually accepted.
ast_live_accept: assert property (in_valid |-> s_eventually in_ready);
// The watched item is eventually delivered.
ast_live_deliver: assert property (tracking |-> s_eventually (ahead == 0 && pop));
```

- **Without a fairness assumption both fail**, each with a loop: the
  consumer never reads, the FIFO fills, and the producer waits forever
  (`ast_live_accept`, an 11-cycle loop) or the watched item is never
  delivered (`ast_live_deliver`, a 4-cycle loop). That is the environment's
  fault, not the design's: no FIFO can make progress if nothing ever reads
  it. The fix goes in the bench, not the RTL.
- **The fairness assumption** says the consumer is ready infinitely often:

  ```systemverilog
  asm_consumer_fair: assume property (s_eventually out_ready);
  ```

  With it, both properties pass in seconds (`klive` and `lic3`), and the
  five safety checks still pass. Like any assumption, it narrows what is
  checked: the bench now says nothing about a consumer that stops reading
  for good.
- **Nothing new is caught.** `ast_in_ready` already fixes `in_ready` on every
  cycle, so a FIFO that starves its producer fails that safety check first.
  A precise safety check can imply liveness; here the liveness properties
  state the promise directly rather than adding coverage.
