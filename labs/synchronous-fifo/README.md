# Synchronous FIFO

The designs of the chapter *Synchronous FIFO*, in SystemVerilog and VHDL. All three are queues between two handshakes, with the same ports and a `count` of the words inside. `fifo_count` keeps two addresses and a counter. `fifo` has no counter, because its two pointers have one bit more than an address and their difference is the count. `fifo_ram` reads its memory with a clock, as a block RAM does, and holds one word more in its output register.

```bash
uv run tools/run.py synchronous-fifo
```

One test file serves all of them. It keeps a queue of its own beside the design, and at every clock it compares the count and the word on offer with that queue. The tests fill and empty the design, keep both sides busy, let both sides stop at random and reset a full design.

The planted faults are the same in both languages. The faulty `fifo_count` counts up on every write, even when a word leaves in the same clock. The faulty `fifo` moves its read pointer when there is nothing to read. The faulty `fifo_ram` fetches a word only when its output register is empty, so it passes every word in order at half the rate.

`formal/synchronous-fifo/same_fifo.sby` proves that `fifo_count` and `fifo` give the same outputs for every sequence of inputs, for a FIFO of four words of two bits. `bug_is_found.sby` compares the faulty `fifo_count` with `fifo`, and has to find a sequence that tells them apart.

```bash
WAVES=1 uv run tools/run.py synchronous-fifo --stage sim
surfer build/synchronous-fifo/fifo_count/sim-icarus/fifo_count.fst
```
