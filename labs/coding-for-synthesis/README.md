# Code a Synthesizer Can Read

Two small designs that a simulator and a synthesizer have to read in the same way.

| Design | What it does |
| --- | --- |
| `utf8_length` | tells the length of a UTF-8 character from its first byte, with `casez` in SystemVerilog and `case?` in VHDL |
| `leading_ones` | counts the ones at the front of a byte with a loop |

```bash
uv run tools/run.py coding-for-synthesis
```

Both tests go through all 256 bytes. The first one also sends a byte with unknown bits, and only Icarus can run that part for SystemVerilog, because Verilator has no unknown values. The lab proves that the two languages describe the same circuit.

A linter can read every design of the repository in one go.

```bash
verible-verilog-lint --rules_config_search hdl/sv/*/*.sv
```

The file `.rules.verible_lint` at the top of the repository sets the names it expects for parameters. Verible still points at two state machines whose `case` has no `default`. Both give the next state a value before the `case`, so neither of them makes a latch.
