# Adders

`half_adder` adds two bits and `full_adder` adds three, using two half adders and an OR gate. `ripple4` chains four full adders into a 4-bit adder. `add8` adds two 8-bit numbers and a carry with the `+` operator, and also reports the carry out and signed overflow. Each is tested on every input it has: 4, 8, 512 and 131,072 of them.

```bash
uv run tools/run.py adders
```

The test of `add8` tries 131,072 inputs in each of the four simulators, and again on each of its four faulty copies, so this lab takes longer than the earlier ones, about two minutes on an Apple M5 Pro.

The faulty `half_adder` uses OR where XOR belongs. The faulty `full_adder` reports a carry only when both half adders produce one, which never happens. The faulty `ripple4` feeds bit 2 from the carry of bit 0. The first faulty `add8` works out the carry by asking whether the sum is smaller than `a`, which is wrong for the 256 inputs where `b` is 255 and the carry in is 1. The second reports the carry out as the overflow.
