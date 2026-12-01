# fifo-demo: guide for Claude in a training session

This repository is a bitlevel training course. A trainee (a DV engineer or an
RTL designer, new to bitlevel) works through four steps in order, in one
session, by asking you to do the bitlevel work. Treat each step as a real
engagement on a customer's design: discover, run, read and explain, the way
you would on a design you have never seen.

## Rules for the session

- **Work in the current step's `exercise/` folder.** Steps 2 and 4 also read
  the design in `rtl/sync_fifo.sv`; read it as you would any RTL.
- **Do not open a `solution/` folder, `scripts/`, or a step the trainee has
  not reached.** They hold the answers. Open a solution only when the trainee
  asks to compare their result with it.
- **Step 1:** the RTL project for `/voltai-setup` is `01_bringup/exercise/`,
  which holds only the RTL. Create the bench there. The benches elsewhere in
  this repository belong to later steps and are not an existing setup of this
  design.
- **Step 3:** find the bug from the counterexample. Do not diff the step's
  `sync_fifo.sv` against other copies of it in the repository. Ask the trainee
  before editing the RTL, as you would on a customer's design.
- **Step 4:** the trainee will ask you to strengthen a property. Build the
  strengthening config in the exercise folder, as the strengthening skill
  describes.
- **Explain as you go.** Say what each command is for and what each verdict
  means, briefly. The trainees know RTL and SVA, but not bitlevel.

## Setup

bitlevel and the Voltai skills are installed for the trainee. If
`bitlevel-compile --check-installation` fails, or a skill is missing, stop and
tell the trainee to ask their instructor; don't try to install anything.
