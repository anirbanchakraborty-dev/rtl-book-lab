# Designs That Fit Any Type

A register slice holds one payload between a source and a sink, and it never looks inside the payload. A peak holder keeps the largest value it has seen, so it needs a comparison and nothing else. Both are written once, for a type that is named only where they are used. The level meter uses them for a reading, which is a channel number beside a signed level, and for the level alone.

| Design | What it does |
| --- | --- |
| `level_meter` | Passes readings through a register slice and holds the largest level that has left. SystemVerilog uses type parameters, and VHDL uses packages with a generic type. |
| `level_meter_entities` | The same meter in VHDL, built from entities with a generic type. It runs in NVC alone, because GHDL 6.1.0 crashes on such an entity. |

```bash
uv run tools/run.py generic-design
```

The test sends 128 readings with random pauses on both sides, and checks each reading that leaves and the peak after every clock. A second test starts with negative levels, which a comparison without a sign gets wrong. The equivalence check compares the SystemVerilog and VHDL versions of `level_meter`.
