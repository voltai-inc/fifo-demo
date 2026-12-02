# Step 2: Assertions

**Scenario:** your agent has proposed a set of properties for `sync_fifo`,
based on its spec (the behaviour listed in the top-level README). Review them
and run them.

[`exercise/`](exercise/) is a complete bench: the same clock and reset as
step 1, the design from `rtl/`, and `sync_fifo_checker.sv`, the proposed
properties: five assertions and a cover. The checker is **black-box**: it
reads only the FIFO's ports and keeps its own model of how many items the
FIFO should hold.

## What to ask

```text
Run the bench in 02_assertions/exercise and explain the results.
```

## What to look for

- What each assertion in the checker says, in plain words.
- The verdict of each one, and what that verdict proves: for some number of
  cycles, or for all time?
- The `vacuity@N` note beside each pass.

## Questions to ask Claude

- How does `ast_data_integrity` check every item, when it only watches one?
  What is `pick_this`, and why is it left undriven?
- What would a vacuous pass be here, and how does the run rule it out?
- Show me the trace for `cov_item_delivered`: an item going all the way
  through.
- How is this different from running the same checks in simulation?

## Bonus: ask for a missing check

```text
Add a check that an item pushed into an empty FIFO is on out_data on the
next cycle. Prove it, and tell me whether the checker already covered it.
```

Does the assertion Claude writes say what you asked? Is it proven? Did the
other checks already cover it?

Compare afterwards: [`solution/README.md`](solution/README.md).
