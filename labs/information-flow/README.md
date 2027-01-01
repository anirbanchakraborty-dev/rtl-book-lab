# Proving a Secret Cannot Leak

A lock compares a guess with its secret code, one digit in each clock cycle. Five proofs ask whether anyone who watches its outputs can learn the code, and a test plays a thief with a stopwatch.

| File | What it holds |
| --- | --- |
| `hdl/sv/information-flow/lock.sv`, `hdl/vhdl/information-flow/lock.vhd` | The lock, which always looks at all four digits |
| `tb/information-flow/test_lock.py` | An ordinary test of the answers, and the thief |
| `formal/information-flow/two_locks.sv` | Two locks with different codes and the same guesses, which must look alike |
| `formal/information-flow/taint_proof.sv` | The rule that the mark of the code never reaches `busy` or `done` |
| `tools/taint.py` | Adds a second wire to each wire of a netlist, which says whether the secret can change it |

The planted fault, in `hdl/bugs/information-flow`, is a lock that answers as soon as a digit is wrong. All its answers are correct, so only the thief and the proofs find it.

Three of the proofs are expected to fail. `two_early.sby` and `taint_early.sby` read the fast lock. `taint_answer.sby` reads the good one and asks that even the answer does not depend on the code, which no useful lock can promise.
