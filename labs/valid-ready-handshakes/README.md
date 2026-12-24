# Valid-Ready Handshakes

The designs of the chapter *Valid-Ready Handshakes*, in SystemVerilog and VHDL. All four have the same ports, a word with `valid` and `ready` on each side. `half_buffer` holds one word and passes one every two clocks. `stream_register` holds one word and passes one every clock, but its `in_ready` is computed from `out_ready` in the same clock. `skid_buffer` adds a second register, so that its `in_ready` comes from a flip-flop. `chain` puts `STAGES` of them in a row, and its parameter `SKID` chooses between the last two.

```bash
uv run tools/run.py valid-ready-handshakes
```

One test file serves all of them. Its source and sink stall on purpose and at random, and it checks at every clock that a word on offer is neither changed nor withdrawn before it is taken.

The planted faults are the same in both languages. The faulty `half_buffer` drops its offer after one clock. The faulty `stream_register` says ready only when the next side does, so it stays empty for ever when the sink waits to see a word first. The faulty `skid_buffer` never sends the word in its second register. In the faulty `chain` every stage listens to the last `ready` in place of the one next to it.

Verilator warns about a loop through `ready` in `chain`. Each bit of `ready` comes from the bit after it, so there is none, and `lab.toml` waives the warning with that reason.

```bash
WAVES=1 uv run tools/run.py valid-ready-handshakes --stage sim
surfer build/valid-ready-handshakes/skid_buffer/sim-icarus/skid_buffer.fst
```
