# Step 4: Unbounded proof

**Scenario:** the production FIFO is 64 deep. Prove the step 2 checks at that
size.

[`exercise/`](exercise/) is the step 2 bench with one change in
`project.bl`: `parameters: DEPTH=64`. The RTL and the checker are unchanged.

## What to ask

```text
Run the bench in 04_unbounded_proof/exercise with a 4-minute timeout and
explain the results.
```

Some checks that step 2 proved at depth 8 will not be proven here. Then:

```text
Strengthen ast_data_integrity until it is fully proven.
```

That loads the strengthening skill. It sets up a `--prove` (induction) run,
reads the counterexamples to induction (CTIs) it produces, and adds helper
assertions (lemmas) to the checker until the whole set is proven.

## What to look for

- **The first run:** which checks are `bounded_pass`, and how deep bmc got,
  compared with what it takes to fill a 64-deep FIFO.
- **Induction:** what the base case and the step are, and why a check that is
  true can still fail the step.
- **A CTI:** the state it starts from, and why the design can never reach
  that state from reset.
- **Each lemma:** what it states, and which CTI it rules out.
- **The end:** the readout must say `--prove: COMPLETE`. Anything less
  proves nothing.

## Questions to ask Claude

- Why did the default engines prove this at depth 8 but not at 64?
- Walk me through the first CTI for `ast_data_integrity`. Is that state
  reachable?
- Why do the lemmas read the design's internals, when the checks only read
  its ports?
- With the lemmas in the checker, run the plain bench again. What changed?

Compare afterwards: [`solution/README.md`](solution/README.md).
