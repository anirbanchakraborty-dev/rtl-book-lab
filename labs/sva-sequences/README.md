# Sequences and Properties Over Time

A small design that counts the ones of an 8-bit word, one bit per clock, and a module with the rules it has to follow from one clock to the next. In SystemVerilog the rules are concurrent assertions. In VHDL a process keeps the past in registers and checks the same rules.

| Design | What it checks | Planted faults |
| --- | --- | --- |
| `ones_watched` | the result comes after eight clocks, is the number of ones, and stays until it is taken, and the counter takes no word before that | four, two of which the test does not see |
| `sequence_forms` | fourteen forms of rule in SystemVerilog, compared with a model in Python over 2,000 random clocks | none |

```bash
uv run tools/run.py sva-sequences
uv run tools/run.py sva-sequences --stage bug
```

`sequence_forms` runs in Verilator only. Four of its rules are reported wrongly by Verilator 5.054, and four more say the same in a form it handles correctly. The test expects exactly this picture, so it fails if another version of Verilator behaves differently. The counts are in `build/sva-sequences/sequence_forms/sim-verilator/log.txt`.
