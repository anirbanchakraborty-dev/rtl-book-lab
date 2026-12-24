# Blocking and Nonblocking

Three small circuits that turn on when an assignment takes effect. `delay3` passes a number through three registers written in one clocked block. `delay2` does the same with two registers in two separate blocks. `sum3` adds three numbers in steps, through an intermediate total, and stores the result.

The tests of the two delay lines send 1, 2, 3 and so on, one number for each rising edge, and check how far behind the output is. The test of `sum3` adds two fixed triples and 200 random ones, and expects each sum after a single edge.

```bash
uv run tools/run.py blocking-nonblocking
```

The faulty `delay3` uses blocking assignments in SystemVerilog and variables in VHDL, so the three registers become one. The faulty `sum3` does the reverse. Its total is a nonblocking assignment, or a signal in VHDL, and each sum uses the total of the edge before.

The faulty `delay2` uses blocking assignments in two blocks, and its output depends on which block the simulator runs first. Verilator shows every number one edge early, and Icarus Verilog shows only every second number, twice. This fault has no VHDL version, because two processes there can share only a signal or a protected shared variable.
