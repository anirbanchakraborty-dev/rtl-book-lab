# One Circuit in Two Languages

`majority` outputs 1 when at least two of its three inputs are 1. The test tries all eight input rows and reports each wrong one. The planted bug leaves out one product term, so exactly one row is wrong.

```bash
uv run tools/run.py two-languages
```
