# fifo-demo: formal verification of a FIFO with bitlevel

A hands-on course for DV engineers and RTL designers. You verify a
single-clock FIFO ([`rtl/sync_fifo.sv`](rtl/sync_fifo.sv)) with bitlevel, by
asking Claude Code to do the work: set up a bench, run it, read the results,
debug a failure, and close a proof. You write no SVA yourself. You decide
what to ask for, and you check what comes back.

Run the four steps in order, in **one Claude Code session** started at the
root of this repository.

| Step | You ask Claude to | You see |
|---|---|---|
| [1. Bring-up](01_bringup/) | set up a bitlevel bench on the bare RTL (`/voltai-setup`) | a bench written and explained, its covers reached in a short smoke run |
| [2. Assertions](02_assertions/) | run a bench with a full property checker, and explain the verdicts | every check proven for all time, data integrity included |
| [3. Bug hunt](03_bug_hunt/) | run the same checker on a changed FIFO, and debug what fails | a counterexample, and a one-line root cause found from it |
| [4. Unbounded proof](04_unbounded_proof/) | run the bench on a 64-deep FIFO, then strengthen what it can't prove (the strengthening skill) | `bounded_pass` turned into a full proof by a few lemmas |

Each step's folder has a `README.md` with the scenario and what to ask, an
`exercise/` folder you work in, and a `solution/` folder to compare with
afterwards.

## Setup

1. **bitlevel** (tested with 0.8.0): put `bitlevel-compile` and
   `bitlevel-analyze` on your `PATH`, and check them:

   ```bash
   export PATH=/path/to/bitlevel/release:$PATH   # a build tree's release/ or an install's bin/
   bitlevel-compile --check-installation
   ```

2. **Claude Code** with the Voltai skills installed (`bitlevel`,
   `voltai-setup`, `strengthening`).

3. Start one session at the repository root, and keep it for all four steps:

   ```bash
   cd fifo-demo && claude
   ```

[`CLAUDE.md`](CLAUDE.md) tells Claude how to behave in the course: work in the
current step's `exercise/` folder, and don't look at the solutions.

## The design

![sync_fifo block diagram: a producer and a consumer on valid/ready handshakes, an 8-slot storage array with write and read pointers, an item count, and the control equations](docs/sync_fifo.svg)

`sync_fifo` is an 8-deep, 8-bit FIFO with valid/ready handshakes on both
sides. The diagram shows it holding four items, A (the oldest) to D:
`rptr` points at A, which is on `out_data`, and `wptr` at the next free slot.

- **Push**: an item goes in on a cycle where `in_valid && in_ready`.
- **Pop**: an item leaves on a cycle where `out_valid && out_ready`.
- `out_data` shows the oldest item whenever `out_valid` is high (no read
  latency).
- `in_ready` is high when the FIFO has room, and also when it is full but an
  item is popped on the same cycle (full throughput).
- `out_valid` is high exactly when the FIFO holds an item.
- Items leave in the order they arrived, unchanged.

Inside, there are only a storage array `mem`, write and read pointers `wptr` and
`rptr`, and an item `count`.

## Reading the verdicts

| Verdict | Means |
|---|---|
| `covered` | the cover was reached; its trace shows how |
| `uncoverable` | proven impossible to reach: a red flag if you expected it to happen |
| `pass` | proven for every trace, of any length |
| `bounded_pass` | no failure in the first N cycles (the `@N` in the summary). Not a proof |
| `fail` | a trace breaks the assertion: a counterexample |
| `conditional_pass` | under `--prove` (step 4): proven only if the rest of the set is. Nothing is proven until the readout says `--prove: COMPLETE` |

## For instructors

[`scripts/check_all.sh`](scripts/check_all.sh) runs every bench in the course
(the exercises of steps 2 to 4 and every solution) and checks each one still
gives the verdicts the READMEs describe. Run it after a bitlevel upgrade or an
edit to the course; it takes about two minutes.
