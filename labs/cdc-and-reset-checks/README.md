# Verifying Clock and Reset Crossings

Two designs send information between two clocks, and a synchronizer that is sometimes in doubt shows whether they bear it. `count_crossing` shows a count on another clock, and `clearable_fifo` is an asynchronous FIFO that can be emptied from the side of the source.

| File | What it holds |
| --- | --- |
| `hdl/sv/cdc-and-reset-checks/count_crossing.sv`, `hdl/vhdl/…/count_crossing.vhd` | a count that crosses in Gray code and is turned back into a number |
| `hdl/sv/cdc-and-reset-checks/clearable_fifo.sv`, `hdl/vhdl/…/clearable_fifo.vhd` | the FIFO, and the question and answer by which both sides are emptied |
| `tb/cdc-and-reset-checks/synchronizer.sv`, `synchronizer.vhd` | for simulation only, a synchronizer that takes the old or the new bit when the bit has just changed |
| `tb/cdc-and-reset-checks/test_count.py`, `test_clear.py`, `test_order.py` | the tests of the count, of the clear, and of the FIFO alone |
| `formal/cdc-and-reset-checks/synchronizer.sv` | the same doubt for a proof, where the solver chooses |
| `formal/cdc-and-reset-checks/reset_time.sv` | how long both resets have to last |
| `tools/crossings.py` | lists the signals of a design that pass from one clock to another |

The synchronizer and its relatives come from `hdl/sv/clock-domain-crossing/` and `hdl/vhdl/clock-domain-crossing/`, and the FIFO from the folders named `asynchronous-fifo`.

There are three planted faults in the designs of this lab. `binary_count` sends the count as a binary number, `impatient` empties the side of the source without waiting for the other side, and `one_side` empties only the side of the source. The first two pass their tests as long as the synchronizers are never in doubt, and the lab runs them both ways to show it. The FIFO with binary pointers passes even with doubt, because it only asks whether two pointers are equal or one round apart.

Four of the proofs are bounded. They look at the first 16 or 24 steps and say nothing about later ones.
