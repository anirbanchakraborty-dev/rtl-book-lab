# A Tour of RTL Design and Verification

`decade_counter` counts from 0 to 9 at each rising clock edge where the enable is 1, and then returns to 0. A cocotb test compares it with a Python model over 1,000 edges. The planted bug counts to 10, and a formal proof shows that the correct counter never passes 9 while the solver finds the shortest way to make the faulty one do so.

```bash
uv run tools/run.py rtl-tour
```
