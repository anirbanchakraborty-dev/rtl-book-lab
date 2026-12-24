# Counters

Four counters built from a register and an adder. `counter4` counts from 0 to 15 with an enable and a carry. `counter8` joins two of them, so that the carry of the lower half enables the upper half. `updown8` counts up or down and can be loaded with any number. `tick10` gives a pulse of one clock at every tenth clock.

The tests of the first three set random inputs before each edge and keep their own count in Python. The test of `tick10` notes the clock of each tick over 100 clocks and checks that the ticks are ten clocks apart.

```bash
uv run tools/run.py counters
```

The planted faults are the same in both languages. The faulty `counter4` leaves the enable out of its carry, and the faulty `counter8` is built from two such counters. It jumps from 63 to 79 when it should stand still. The faulty `updown8` asks for the enable before the load, so a load is lost while the counter is counting. The faulty `tick10` counts to 10 and ticks at every eleventh clock.

The ticks are worth a look in Surfer.

```bash
WAVES=1 uv run tools/run.py counters --stage sim
surfer build/counters/tick10/sim-icarus/tick10.fst
```
