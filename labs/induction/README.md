# Induction

The lab of the chapter *Induction*. It proves rules for every clock after reset, from the first steps and one general step.

```bash
uv run tools/run.py induction
uv run tools/run.py induction --stage proof
```

The runs that end with "neither proved nor refuted" leave the steps that the solver could not rule out as `trace_induct.vcd` under `build/induction/<design>/proof-<name>/work/engine_0/`, and Surfer opens it. The runs that end with a counterexample leave `trace.vcd` in the same folder.
