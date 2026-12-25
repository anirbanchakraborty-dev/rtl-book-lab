# Cover and Assume

A counter of ones that reads its word first and raises `in_ready` one clock later. It counts correctly only if the sender keeps the word on the wires until then, so a proof has to assume that. The lab shows what the assumption does, how one assumption too many hides a fault, and how covers show that something is left to prove.

| Design | What it checks | Planted faults |
| --- | --- | --- |
| `late_ones` | the SystemVerilog counter with `formal/cover-and-assume/late_checks.sv`, whose assumptions are switched on and off by the `.sby` files | `never_takes`, which breaks no rule and reaches almost no cover, and `one_clock_offer`, which passes when the receiver is assumed to be always ready |
| `late_with_contract` | the VHDL counter with the same rules, assumptions and covers in PSL | the same two |

```bash
uv run tools/run.py cover-and-assume
uv run tools/run.py cover-and-assume --stage proof
```

The files that end in `_cases.sby`, together with `cases.sby` and `cases_psl.sby`, ask for the covers. Each cover that is reached leaves its shortest way there as a waveform under `build/cover-and-assume/<design>/proof-<name>/work/engine_0/`, and Surfer opens it.
