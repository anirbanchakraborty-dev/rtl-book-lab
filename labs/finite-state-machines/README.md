# Finite State Machines

Four circuits that remember what they are doing. `turnstile` is locked until a coin is paid and locks again after a push. `detect101` watches one bit per clock and reports each `101` in the clock after its last bit. `detect101_mealy` reports it one clock earlier, while the last bit is still at the input. `send_fsm` tells a sender such as `send8` when to load a byte and whether it is busy.

The test of `turnstile` compares the gate with a table of all eight cases and checks that every row was used. The tests of the two detectors send 505 bits and compare the output with the end of the string sent so far. The test of `send_fsm` follows the state diagram in Python and compares both outputs in every clock.

```bash
uv run tools/run.py finite-state-machines
```

The planted faults are the same in both languages. The faulty `turnstile` opens when somebody pushes without paying. The two faulty detectors forget the last `1` of a `101`, or the `10` that follows from it, so they miss the second match in `10101`. The faulty `send_fsm` goes idle after a byte even when the next one is waiting.

The two detectors are worth a look in Surfer, one after the other.

```bash
WAVES=1 uv run tools/run.py finite-state-machines --stage sim
surfer build/finite-state-machines/detect101/sim-icarus/detect101.fst
surfer build/finite-state-machines/detect101_mealy/sim-icarus/detect101_mealy.fst
```

The lab takes about 26 seconds on an Apple M5 Pro.
