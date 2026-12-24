# Multiplexers, Decoders and Encoders

`mux4` passes one of four bits to its output. `decode8` turns a 3-bit number into one active line out of eight, and `encode8` turns the highest active line back into its number. Each is tested on every input it has: 64, 8 and 256 of them.

```bash
uv run tools/run.py mux-decode-encode
```

Three faulty copies of the SystemVerilog multiplexer leave out the branch for `sel = 11`. Each asks Yosys a different question. The first is written with `always @*`, and Yosys warns that it has inferred a latch. The second is written with `always_comb`, and Yosys stops with an error. The third adds `unique`, and Yosys builds a circuit without a latch and without a warning.

```bash
yosys -p "read_verilog -sv hdl/bugs/mux-decode-encode/mux4.sv; proc; stat"
yosys -p "read_verilog -sv hdl/bugs/mux-decode-encode/mux4_comb.sv; proc; stat"
yosys -p "read_verilog -sv hdl/bugs/mux-decode-encode/mux4_unique.sv; proc; opt; stat"
```

The faulty decoder counts its lines from 1, and the faulty encoder gives the lowest active line instead of the highest.
