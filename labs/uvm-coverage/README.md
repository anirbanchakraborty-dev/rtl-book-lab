# Coverage in a UVM Testbench

The calculator of the `uvm-scoreboards` lab gets one more listener, which records what was tried: the pairs of operands and the number of sums that overtake a product. One test asks 2,000 random questions and never looks at the record. The other reads it after every 50 questions and changes the traffic until nothing is missing.

| File in `tb/uvm-coverage/` | What it holds |
| --- | --- |
| `calc_coverage.sv` | the listener with its two covergroups |
| `covered_envs.sv` | the environment with the listener connected |
| `steered_parts.sv` | the recipe for the traffic, and the sequence and the receiver that follow it |
| `covered_tests.sv` | `random_test` and `closing_test` |
| `covered_tb.sv` | the calculator and its links |
| `aim_at_holes.vhd` | a table of 18 cases in VHDL, filled by chance and by aiming at the empty cases |

The calculator and the rest of the environment are read from `hdl/sv/uvm-scoreboards/` and `tb/uvm-scoreboards/`.

Three of the five planted bugs are in the calculator, and two of these show only in the cases that random traffic does not reach. The other two are mistakes in the coverage itself. The VHDL file is run by hand in NVC or GHDL.
