# Assertions

A FIFO that checks itself. The assertions sit in the SystemVerilog and the VHDL, beside the lines they watch, and the test looks at the ports only.

| Design | What it checks | Planted faults |
| --- | --- | --- |
| `fifo_checked` | the count stays within the depth and agrees with the distance between the pointers | four, one of which these checks do not see |
| `fifo_watched` | the same FIFO with `handshake_checks` on both of its sides: a word on offer stays, unchanged, until it is taken | two, one of which the test does not see |

```bash
uv run tools/run.py assertions
uv run tools/run.py assertions --stage bug
```

For a planted fault, the runner says `caught by a check in the design` when only an assertion stopped it, and `caught` when the test failed. The messages themselves are in `build/assertions/<design>/bug-<n>-<simulator>/log.txt`.
