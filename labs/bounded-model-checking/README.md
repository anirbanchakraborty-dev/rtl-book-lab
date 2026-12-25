# Bounded Model Checking

The counter of ones from *Sequences and Properties Over Time* once more. This time no test drives it. SymbiYosys tries every possible input for a number of clocks and reports the shortest way to a failure.

| Design | What it checks | Planted faults |
| --- | --- | --- |
| `serial_ones` | the SystemVerilog counter with the rules of `formal/bounded-model-checking/ones_checks.sv`, for forty steps from a reset and for forty steps from registers at 0 | six, each found in a proof that is expected to fail |
| `ones_with_psl` | the VHDL counter with its PSL rules, which GHDL turns into Verilog and `tools/psl_rules.py` turns into assertions | the same six |

```bash
uv run tools/run.py bounded-model-checking
uv run tools/run.py bounded-model-checking --stage proof
```

A passing run of this kind is no proof for all time, so the runner prints `no failure in 40 steps` for it. The fault in `offer_times_out` shows why: it gives up a result after sixteen clocks of waiting, a run of twenty steps finds nothing, and a run of forty finds it at step 26.

Each counterexample is saved as `trace.vcd` under `build/bounded-model-checking/<design>/proof-<name>/work/engine_0/`, and Surfer opens it.
