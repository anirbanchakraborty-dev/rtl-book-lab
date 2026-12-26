# Covergroups, Bins and Crosses

Covergroups that record which traffic a test has produced, and phases drawn until no pair of rates is missing. The design is `fifo` from the lab `synchronous-fifo`.

| File in `tb/covergroups/` | What it shows |
| --- | --- |
| `dice_tb.sv` | two dice and the 36 pairs that they can show |
| `fifo_coverage.sv` | a package with the covergroups for the FIFO and a class that draws phases at the edges |
| `covered_tb.sv` | the FIFO under random phases, then under phases at the edges until no pair of rates is missing |

The class `phase` comes from the lab `randomization-and-constraints`, and so does the need for the solver `z3`. The numbers drawn may differ with another version of Verilator or z3.

```bash
uv run tools/run.py covergroups
verilator_coverage --report hier build/covergroups/covered_tb/bench/coverage.dat
```
