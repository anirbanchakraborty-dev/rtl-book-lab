# Reset and Unknown Values

Three small circuits with a reset. `register8_sync` is an 8-bit register whose reset is read at the rising edge of the clock, and `register8_async` is the same register with a reset that acts at once. `counter3` counts from 0 to 7 and starts again, and its reset is what gives it a first value.

Both registers are compared with their expected contents over 1,000 rising edges with random data, enable and reset. Each also has a test of what makes it different: the first must ignore a reset that comes and goes between two edges, and the second must clear itself while the clock stands still. The test of the counter resets it, follows it for twenty edges, and does both a second time.

```bash
uv run tools/run.py reset-and-x
```

Each design has one planted fault. The faulty `register8_sync` reads the enable before the reset, so a reset is lost whenever the enable is 1. The reset of the faulty `register8_async` waits for the clock. The faulty `counter3` has a reset input that nothing reads.

The faulty counter is worth running by hand. Icarus Verilog, NVC and GHDL keep its value unknown and fail the test at the first check. Verilator has no unknown value. It starts the counter at a random number, which is 7 with the seed used here, so the first twenty checks pass and only the second reset shows the fault.
