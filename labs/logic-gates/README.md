# Logic Gates and Boolean Algebra

`majority_sop` and `majority_nand` compute the same function, first as a sum of products and then with NAND gates alone. A formal proof shows that the two agree for every input, and finds the input where a miswired NAND gate does not.

```bash
uv run tools/run.py logic-gates
```
