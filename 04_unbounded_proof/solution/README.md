# Step 4: reference result

Five lemmas, at the end of [`sync_fifo_checker.sv`](sync_fifo_checker.sv),
close the proof at `DEPTH=64`. [`prove/`](prove/) is the strengthening config
(`--prove` selects every `ast_*` assertion; covers stay in the plain bench).
A strengthening run of your own may name its lemmas differently, or find a
different set. What counts is `--prove: COMPLETE`.

| Run | Before (exercise) | After (solution) |
|---|---|---|
| plain bench, 1 minute | 3 `pass`, 2 `bounded_pass` (`ast_data_integrity@25`, `ast_out_stable@34`) | all 10 `pass`, in under 1 s |
| `prove/`: `--prove --kind-depth 1` | `INCOMPLETE`: 4 of 5 open, each with a CTI | `--prove: COMPLETE`: all 10 proven, in about 1 s |

## Why depth 64 is hard

At depth 8, IC3 finds an invariant for the whole FIFO in seconds. At 64, the
storage is 512 bits and the counts are wider, and IC3 doesn't converge in
minutes. bmc checks only about 25 to 35 cycles in a minute, which is less
than the 64 pushes it takes to fill the FIFO. So `bounded_pass@25` says
nothing about a full FIFO.

## The first CTI

Induction has two parts. The *base case*: nothing fails in the first cycles
from reset. The *step*: from **any** state where every assertion holds at
cycle T, every assertion still holds at T+1. A CTI is a state where the step
breaks. The first one for `ast_data_integrity`:

- The checker is watching the item at the head of the FIFO (`tracking`,
  `ahead` = 0, `tracked_data` = 124).
- `count` is 1, but `wptr` and `rptr` are both 63.
- A push writes slot 63, the watched item's slot, and the item that comes out
  next is 125, not 124.

Reset never leads to `count` = 1 with `wptr == rptr`: the step started from a
state the design can't reach. The fix isn't in the design. It is a lemma
that rules the state out (`ast_LEM_ptr_geometry`), which must itself be true
and proven in the same set.

## The lemmas

| Lemma | States | Rules out |
|---|---|---|
| `ast_LEM_occ_range` | `occ <= DEPTH` | a model holding more items than the FIFO has slots. Without it, `ast_in_ready` and `ast_no_overflow` have CTIs |
| `ast_LEM_count_is_occ` | `sync_fifo.count == occ` | the design's count disagreeing with the model |
| `ast_LEM_ptr_geometry` | `wptr == rptr + count` (mod `DEPTH`) | the pointers disagreeing with the count: the CTI from the exercise, where `count` = 1 but `wptr == rptr` |
| `ast_LEM_ahead_in_fifo` | `tracking \|-> ahead < occ` | a watched item that is not inside the FIFO |
| `ast_LEM_tracked_slot` | `tracking \|-> mem[rptr + ahead] == tracked_data` | the watched item's slot holding something else |

The argument, top down: the data check needs the watched item to be in its
slot when it reaches the head (`ast_LEM_tracked_slot`). That slot keeps its
value as long as no push lands on it, and pushes land at `wptr`. Since
`wptr = rptr + count` (`ast_LEM_ptr_geometry`) and the watched item is fewer
than `count` slots past `rptr` (`ast_LEM_ahead_in_fifo`, with
`ast_LEM_count_is_occ`), the slot is never `wptr`, except on the cycle the
item leaves. `ast_LEM_occ_range` keeps the counts in range, so that "fewer
than" holds as numbers and not because of a wrap.

**Each lemma is needed.** With any one removed, the `--prove` run stays
`INCOMPLETE`, except `ast_LEM_count_is_occ`:

| Removed | Result |
|---|---|
| `ast_LEM_occ_range` | 4 open: `ast_in_ready`, `ast_no_overflow`, `ast_LEM_tracked_slot`, `ast_data_integrity` |
| `ast_LEM_ptr_geometry` | 3 open: `ast_out_stable`, `ast_LEM_tracked_slot`, `ast_data_integrity` |
| `ast_LEM_ahead_in_fifo` | 2 open: `ast_LEM_tracked_slot`, `ast_data_integrity` |
| `ast_LEM_tracked_slot` | 1 open: `ast_data_integrity` |
| `ast_LEM_count_is_occ` | still `COMPLETE` |

bitlevel proves `count == occ` itself: its `latch_sweep` model transform finds
the two registers equal and merges them. The lemma stays because the argument
above uses it, and a tool without that sweep needs it. A strengthening run on
the exercise may therefore end with four lemmas, not five.

**Black box, white box.** The step 2 checks read only ports. The lemmas read
the design's pointers, count and storage: they are facts about this
implementation, needed for the proof and not part of the spec. A different
FIFO with the same ports needs different lemmas, but the same checks.
