# Bits, Numbers and Four-State Signals

`widen` extends a 4-bit number to 8 bits as unsigned and as signed, and `narrow` keeps the low four bits of an 8-bit number and reports whether the value still fits. `two_drivers` drives one wire from two places. That is a mistake in a real circuit, so it is simulated only, on the three simulators that can show the unknown value.

```bash
uv run tools/run.py bits-and-numbers
```
