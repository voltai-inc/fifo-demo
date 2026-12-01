# fifo-demo: verifying a FIFO with bitlevel

Learn bitlevel in four steps by verifying a small FIFO with Claude Code.

## Setup

bitlevel and the Voltai skills come installed. Start Claude Code at the
repository root, and do all four steps in that one session:

```bash
cd fifo-demo && claude
```

Step 1 checks the installation first, and stops with a report if anything is
missing.

## The design

![sync_fifo block diagram: producer and consumer on valid/ready handshakes, an 8-slot storage array holding four items, with write and read pointers and an item count](docs/sync_fifo.svg)

[`rtl/sync_fifo.sv`](rtl/sync_fifo.sv) holds up to 8 items of 8 bits, with
valid/ready handshakes on both sides:

- An item goes in when `in_valid && in_ready`, and leaves when
  `out_valid && out_ready`.
- `out_data` is the oldest item whenever `out_valid` is high.
- `in_ready` is high when there is room, or when the FIFO is full and an item
  leaves on the same cycle.
- `out_valid` is high when the FIFO holds at least one item.
- Items leave in the order they arrived, unchanged.

## The steps

| Step | Ask Claude |
|---|---|
| [1. Bring-up](01_bringup/) | `/voltai-setup sync_fifo` |
| [2. Assertions](02_assertions/) | `Run the bench in 02_assertions/exercise and explain the results.`, then ask for one more check (in the step's README) |
| [3. Bug hunt](03_bug_hunt/) | `Run the bench in 03_bug_hunt/exercise and debug anything that fails.` |
| [4. Unbounded proof](04_unbounded_proof/) | `Run the bench in 04_unbounded_proof/exercise and explain the results.`, then `Strengthen ast_data_integrity until it is fully proven.` |

Each step's README gives the scenario and what to look for. Open its
`solution/` folder only after you finish the step.
