# How a Simulator Orders Events

Everything that happens at one moment of simulated time is still worked through in some order. These designs show where SystemVerilog and VHDL choose a different order.

- `copied_clock` has two registers in a row, and the second one uses a copy of the clock. A number needs two edges in SystemVerilog and one in VHDL.
- `zero_pulse` computes a value that is always 0 and counts the pulses on it. VHDL shows a pulse that lasts no time at all.
- `one_clock` stores in its second register at every second edge, with an enable. It gives the same answer in all four simulators.

`zero_pulse` uses a computed value as a clock on purpose, so the lab simulates it and does not synthesize it.

```bash
uv run tools/run.py event-scheduling
```

The faulty versions in `hdl/bugs/event-scheduling` give the second register of `one_clock` a divided clock, or let it store at the wrong half of the edges.
