# Multiply and Divide

A product or a quotient can be calculated in one clock by a large circuit, or in several clocks by a small one. The lab holds three designs in SystemVerilog and VHDL, each with a valid/ready handshake on both sides.

| Design | What it does |
| --- | --- |
| `direct_multiplier` | uses the operator `*` and has the product after one clock |
| `serial_multiplier` | adds one partial product in each clock, with one adder |
| `serial_divider` | finds one bit of the quotient in each clock, with one subtractor |

The numbers are unsigned, and each design is built for 8 and for 4 bits. The tests try all 256 pairs of 4-bit numbers. For 8 bits they try the smallest and largest numbers with each other and 300 random pairs. They also check the number of clocks, a sink that makes the result wait, a reset in the middle of the work and, for the divider, a division by zero.

The planted faults are the same in both languages. The faulty `direct_multiplier` calculates the product with too few bits and loses the upper half. The faulty `serial_multiplier` loses the carry of its adder. The faulty `serial_divider` doesn't subtract when the two numbers are equal.

`formal/multiply-divide/product.sby` proves for 4 bits that every product is right, and `quotient.sby` proves that quotient and remainder belong to the numbers taken. `bug_is_found.sby` tries the second proof with the faulty divider and has to find a pair of numbers that breaks it.

```bash
WAVES=1 uv run tools/run.py multiply-divide --stage sim
surfer build/multiply-divide/serial_multiplier-WIDTH4/sim-icarus/serial_multiplier.fst
```
