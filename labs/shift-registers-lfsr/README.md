# Shift Registers and LFSRs

Four registers that move every bit one place to the left in each clock. `shift8` takes in one bit per clock and holds the last eight. `send8` loads a byte and sends it over one wire, top bit first. `lfsr4` and `lfsr8` make their own input with XOR gates and run through 15 and 255 values before they repeat.

The test of `shift8` sets random inputs and keeps its own copy of the row in Python. The test of `send8` sends all 256 bytes and collects their bits. The test of `lfsr4` checks that the first 15 values are the numbers from 1 to 15 in some order and that they repeat, and the test of `lfsr8` counts the clocks until the first value comes back.

```bash
uv run tools/run.py shift-registers-lfsr
```

The planted faults are the same in both languages. The faulty `shift8` moves the bits to the right. The faulty `send8` takes its output one place too low, so the top bit is never sent. The faulty `lfsr4` is reset to 0 and stays there. The faulty `lfsr8` leaves out one tap and repeats after 127 clocks.

The sender is worth a look in Surfer.

```bash
WAVES=1 uv run tools/run.py shift-registers-lfsr --stage sim
surfer build/shift-registers-lfsr/send8/sim-icarus/send8.fst
```
