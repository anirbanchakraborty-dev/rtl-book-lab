# Memories

The designs of the chapter *Memories*, in SystemVerilog and VHDL. `register_file` holds its words in flip-flops and gives two of them at once, with no clock in the way. `ram` reads at the clock edge, so it fits into a block RAM, and it gives the old word when a word is read and written at the same edge. `ram_bypass` gives the new word instead. `sine_rom` is never written and takes its 256 words from `hdl/data/memories/sine.hex`, which `make_sine.py` beside it prints.

```bash
uv run tools/run.py memories
```

The stage `ram` synthesizes each design for the iCE40 and counts the block RAMs. `block_rams` in `lab.toml` says how many there must be, so a change that pushes a memory out of its block fails the lab.

The planted faults are the same in both languages. The second read port of the faulty `register_file` uses the address of the first. The faulty `ram` writes with a blocking assignment, in VHDL with a variable, and gives the new word where the old one is expected. The faulty `ram_bypass` compares the addresses and forgets to ask whether anything is written, which only the random test notices. The faulty `sine_rom` reads one row ahead.

The build folder of each setting carries the setting in its name.

```bash
WAVES=1 uv run tools/run.py memories --stage sim
surfer build/memories/ram-ADDR_BITS4-WIDTH8/sim-icarus/ram.fst
```
