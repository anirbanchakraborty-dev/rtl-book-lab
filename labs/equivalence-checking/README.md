# Equivalence Checking

Two counters for a garage with 12 places. `garage` works its output `full` out from the count, and `garage_early` keeps `full` in a register of its own. The proofs show that the two give the same outputs, whatever the cars do.

| Proof | What it shows |
| --- | --- |
| `same_garage` | the two counters in SystemVerilog agree |
| `same_garage_mixed` | the first counter in SystemVerilog agrees with the second in VHDL |
| `false_start` | without the rule about the count, the solver starts from 13 cars and decides nothing |
| `finds_facts` | another engine finds the missing fact alone |
| `forgets_a_car`, `forgets_a_car_mixed` | the second counter forgets a car that leaves while another enters |
| `netlist` | the cells made by synthesis from the second counter agree with its source |

```bash
uv run tools/run.py equivalence-checking
uv run tools/run.py equivalence-checking --stage proof
```

The script `pairs.ys` compares the two counters register by register, as the runner's stage `equiv` compares two languages. Run it from its own folder with `yosys pairs.ys`. It leaves one pair unproven.
