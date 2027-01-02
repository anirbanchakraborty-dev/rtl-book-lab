# Signed, Unsigned and Fixed Point

The lab calculates with signed numbers and with fractions, in SystemVerilog and VHDL. A number with 7 fraction bits is read as its pattern divided by 128, so eight bits reach from -1 to 127/128.

| Design | What it does |
| --- | --- |
| `average` | gives the average of two signed numbers, rounded down, without losing the carry of their sum |
| `round_saturate` | takes a number with 14 fraction bits to the nearest one with 7, and holds it at the limits of eight bits |
| `library_round` | does the same with the VHDL package `fixed_pkg`, which rounds a tie to the even neighbor |
| `fixed_mac` | adds up products of two numbers with 7 fraction bits, keeps the exact sum and gives its rounded value |

`library_round` is there for the comparison, so the lab simulates it and does not synthesize it.

```bash
uv run tools/run.py arithmetic-types
```

The tests try all 65,536 pairs of `average` and compare the other designs with exact fractions in Python. The proof in `formal/arithmetic-types` shows for all 1,048,576 inputs of `round_saturate` that no other eight-bit result lies nearer. The faulty versions in `hdl/bugs/arithmetic-types` lose the carry of a sum, wrap around at the limits, cut the fraction off, or read a negative factor or a negative product as a positive one.
