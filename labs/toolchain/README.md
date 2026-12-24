# The Open-Source Toolchain

The lab adds no design of its own. It takes the decade counter of the first chapter through every tool, and its test writes the values seen at 40 edges to `trace.txt` in each simulator's build folder. All four traces have to match `tb/toolchain/expected_trace.txt`.

```bash
uv run tools/run.py toolchain
```
