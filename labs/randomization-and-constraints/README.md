# Random Stimulus That Obeys Rules

Random values that a constraint solver chooses so that all rules hold. The design is `fifo` from the lab `synchronous-fifo`, and it receives phases of traffic drawn at random.

| File in `tb/randomization-and-constraints/` | What it holds |
| --- | --- |
| `rules_tb.sv` | small classes without a design: rules that depend on each other, weights, a dealt deck and a contradiction |
| `phases.sv` | a package with the class `phase`, which describes a stretch of traffic |
| `phases_tb.sv` | the FIFO under 40 random phases, checked against a queue |

Verilator asks the solver [z3](https://github.com/Z3Prover/z3) for the values, so `z3` has to be installed. The numbers drawn may differ with another version of either program.

```bash
uv run tools/run.py randomization-and-constraints
```
