# Step 3: Bug hunt

**Scenario:** a designer changed one line of the FIFO, and the change is
about to be merged. Run the step 2 checker on the new version.

[`exercise/`](exercise/) is the step 2 bench, with one difference: it
compiles the changed copy of the design, `exercise/sync_fifo.sv`, instead of
`rtl/sync_fifo.sv`. The checker is unchanged.

## What to ask

```text
Run the bench in 03_bug_hunt/exercise and debug anything that fails.
```

Then, once you agree with the diagnosis:

```text
Fix it, and run the bench again.
```

## What to look for

- Which assertions fail and which still pass. What does that pattern say
  about the kind of bug this is?
- The counterexample, walked through cycle by cycle: when the FIFO fills,
  which item the checker watches, where it is stored, and what comes out in
  its place.
- The root cause: the line in the RTL, and why the designer probably thought
  it was safe.

## Questions to ask Claude

- Show me the counterexample as a table: one row per cycle, with the signals
  that matter.
- Why do the flow-control checks still pass?
- What would a simulation test have to do to hit this bug? How likely is a
  random test to do it?
- How long would the counterexample be with a 64-deep FIFO?

Compare afterwards: [`solution/README.md`](solution/README.md).
