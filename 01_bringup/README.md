# Step 1: Bring-up

**Scenario:** you have been handed a block's RTL and nothing else. Stand up a
bitlevel bench on it.

[`exercise/`](exercise/) holds only `rtl/sync_fifo.sv`.

## What to ask

```text
/voltai-setup sync_fifo
```

Claude checks the install, reads the RTL, writes the bench
(`exercise/config_rtl/sync_fifo/`: `project.bl`, `files.fl`, `directives.txt`
and a checker of covers), compiles it, and runs a one-minute smoke test. It
may ask you questions on the way; answer them.

## What to look for

- **The decisions it confirms in the RTL.** Which clock, which reset, what
  polarity, and how it knows. These are the choices that, if wrong, give a
  bench that runs and means nothing.
- **The files it wrote.** Open each one. What does each file decide?
- **The smoke run.** Every cover should come back `covered`. Ask about any
  that doesn't.

## Questions to ask Claude

- Why is `cov_in_ready_toggle` first reached at cycle 8, and not earlier?
- `cov_out_data_nonzero` is reached at cycle 0, while the FIFO is still
  empty. How can `out_data` be nonzero then? Is that a bug?
- Show me the trace for one of the covers, and walk me through it.
- What would this bench need next to actually verify the FIFO?

Compare afterwards: [`solution/README.md`](solution/README.md).
