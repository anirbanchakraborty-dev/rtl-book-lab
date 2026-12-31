# Predictors and Scoreboards

A small calculator adds in one clock cycle and multiplies in eight, so its answers can leave in another order than the questions came. Two monitors report the questions and the answers, a predictor computes what each answer should be, and one of two scoreboards compares: in line when the order is kept, or by label when it is not.

| File | What it holds |
| --- | --- |
| `hdl/sv/uvm-scoreboards/calculator.sv`, `hdl/vhdl/uvm-scoreboards/calculator.vhd` | the calculator, with a label on every question and answer |
| `tb/uvm-scoreboards/test_calculator.py` | a short cocotb test with expected values worked by hand |
| `tb/uvm-scoreboards/calc_if.sv` | the interface, with the assertions for an answer that waits |
| `tb/uvm-scoreboards/calc_items.sv` | the question and the answer |
| `tb/uvm-scoreboards/calc_parts.sv` | the drivers, the monitors and the agents |
| `tb/uvm-scoreboards/calc_checks.sv` | the predictor, the scoreboard in line and the scoreboard by label |
| `tb/uvm-scoreboards/calc_envs.sv` | the environment, which builds one of the two scoreboards |
| `tb/uvm-scoreboards/calc_tests.sv` | the sequence, `products_test` and `mixed_test` |
| `tb/uvm-scoreboards/calc_tb.sv` | the clock, the reset and the calculator |

The multiplier inside the calculator is read from the `multiply-divide` lab.

Six planted bugs are run. Four are in the design: a sum replaces the label of a running product, a finished product pushes a waiting sum off the output, the sum loses its carry, and the multiplier has a wrong row. Two are in the testbench: mixed questions are compared in line, and an answer that is reported before its question counts as an error. `products_test` passes with the first three, because it sends no sums.
