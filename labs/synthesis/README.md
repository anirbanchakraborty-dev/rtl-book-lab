# Synthesis

Three small designs for following Yosys from the source text to the gates. `tally` adds `amount` to a running total when `add` is 1. `pick_sum` adds `c` to one of two numbers, written with two additions so that it shows when a tool builds one adder and when it builds two. `decode3` turns the numbers 0, 1 and 2 into three separate wires and gives 000 for a 3.

Each design is synthesized, its gates are written back as Verilog, and the design's own test runs a second time on those gates.

```bash
uv run tools/run.py synthesis
```

The faulty `tally` looks at `add` before `rst`, so a reset that arrives together with an addition is lost. The faulty `pick_sum` leaves `use_b` out of its sensitivity list. The simulators then keep an old result, while the gates come out right. The faulty SystemVerilog `decode3` tells the synthesis tool that every case is listed, when the 3 is missing. It passes its test as source text and fails it as gates. The faulty VHDL `decode3` gives don't-care values for a 3.

The netlists stay in the build folder.

```bash
cat build/synthesis/decode3/gates-sv/gates.v
```
