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

## Bonus: liveness

Every check in the bench is a safety property: something bad never happens.
Ask about the other kind:

```text
What liveness properties can be added to this checker? What fairness
assumptions do they need?
```

What does each property promise, in plain words? Does it pass without a
fairness assumption? If not, what does the trace show, and is that the
design's fault or the environment's? Do the new properties catch anything
the safety checks miss?

Compare afterwards: [`solution/README.md`](solution/README.md).
