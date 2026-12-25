# Assertions for VHDL

The counter of ones from *Sequences and Properties Over Time* again, with its rules written in PSL, the assertion language that is part of VHDL-2008. NVC and GHDL check them without any option.

| Design | What it checks | Planted faults |
| --- | --- | --- |
| `ones_with_psl` | seven rules about `serial_ones`: the result comes after eight clocks and not before, is the number of ones, and stays until it is taken, and the counter takes no word before that | four, the same as in the last lab |
| `psl_forms` | fourteen forms of rule in PSL, for the comparison below | none |

```bash
uv run tools/run.py psl-for-vhdl
uv run tools/run.py psl-for-vhdl --stage bug
uv run tb/psl-for-vhdl/compare_forms.py
```

The last command plays 2,000 random clocks into `psl_forms` in both simulators and compares the reports with the meaning of each rule in `tb/psl-for-vhdl/meanings.py`. GHDL 6.1.0 reports every rule at the right clocks. NVC 1.23.1 gets four of them wrong, and the four rules that end in `_again` say the same in a form it handles correctly. `tests/test_psl_forms.py` expects exactly this, so `uv run pytest` fails if another version behaves differently.
