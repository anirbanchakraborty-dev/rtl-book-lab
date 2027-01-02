# Fuzzing Hardware

A program in C++ makes up lists of bytes, and a testbench plays each list into the capstone's UART as writes, reads and pauses on the line. The counters that Verilator puts into the design say what a list has reached. Lists that reached something new are kept and changed, and a list that breaks a rule is cut down until no byte can be left out.

| File | What it holds |
| --- | --- |
| `tb/coverage-guided-fuzzing/fuzz_tb.sv` | the meaning of the bytes, and the rule that a lost byte leaves a sign |
| `tb/coverage-guided-fuzzing/fuzzer.cpp` | the choice of the lists, the reading of the counters, and the shortening |
| `tb/coverage-guided-fuzzing/lists/silent_loss.txt` | the shortened list that the fuzzer found |
| `tb/coverage-guided-fuzzing/test_lists.py` | a test that plays the stored list in every simulator |
| `hdl/bugs/capstone-build/silent_loss.sv`, `.vhd` | the faulty UART |

In the planted bug, a byte that is lost while the transmitter is at work leaves no sign in the register STATUS. The fuzzer has to find it without a hint, with the seed 7 and at most 3,000 lists. `SEED`, `LISTS` and `CLOCKS` (in millions) in the environment change this, and `BLIND=1` makes every list afresh, without a look at the counters. The stored list then catches the same fault in all four simulators, in SystemVerilog and in VHDL.
