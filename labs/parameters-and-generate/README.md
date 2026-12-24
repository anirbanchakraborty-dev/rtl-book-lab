# Parameters and Generate

Five designs whose size is chosen where they are used. `counter_n` counts in as many bits as `WIDTH` asks for. `mod_counter` runs through `MODULUS` values and works out its own number of bits. `seconds60` joins two of them, with 10 and 6 values, into the seconds of a clock. `adder_n` repeats the full adder of the adders lab once for each bit. `adder_out` holds an `adder_n` and has a register at its output only when `OUTPUT_REG` is 1.

The lab lists several settings for each design with a parameter, and the runner checks, simulates and synthesizes the design at each one.

```bash
uv run tools/run.py parameters-and-generate
```

The planted faults are the same in both languages, and four of the five are hidden at some setting. The faulty `counter_n` changes only its lowest eight bits, which is right at the default width of 8 and wrong at 10. The faulty `mod_counter` wraps at the largest number its bits can hold, so it passes with 2 or 16 values and fails with 10. The faulty `adder_n` gives every bit the first carry, which nobody can see in an adder of one bit. The faulty `adder_out` leaves the carry out of the register, so it passes where there is no register. The faulty `seconds60` has no settings to hide behind. Its tens digit moves without waiting for the tick.

The build folder of each setting carries the setting in its name.

```bash
WAVES=1 uv run tools/run.py parameters-and-generate --stage sim
surfer build/parameters-and-generate/mod_counter-MODULUS10/sim-icarus/mod_counter.fst
```
