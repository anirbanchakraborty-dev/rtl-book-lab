# Subtraction, Comparison and Shifting

`addsub8` adds or subtracts two 8-bit numbers with one adder, and reports the carry and signed overflow. `compare8` says whether two 8-bit numbers are equal and whether the first is less than the second, reading them as unsigned or as signed. `shift8` shifts eight bits left or right by 0 to 7 places with the shift operators of each language, and `shift8_stages` does the same work with three rows of multiplexers. Each is tested on every input it has: 131,072 for the first two and 8,192 for each shifter.

```bash
uv run tools/run.py subtract-compare-shift
```

The lab takes about one minute on an Apple M5 Pro.

The first faulty `addsub8` inverts `b` but forgets to add 1, so every difference is one too small. The second works out overflow from `b` itself, although a subtraction adds the inverted `b`. The first faulty `compare8` reads its inputs as unsigned in both modes. The second takes the sign of the difference as the answer, which is wrong when the subtraction overflows. The faulty `shift8` fills an arithmetic right shift with zeros: in SystemVerilog this happens because one unsigned branch of a `?:` makes the whole expression unsigned, and `$signed` no longer has any effect. The faulty `shift8_stages` copies the sign bit in two of its three rows and shifts in zeros in the other.
