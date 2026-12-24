# Asynchronous FIFO

A FIFO whose source and sink have different clocks. The words stay in a memory that one side writes and the other side reads. Only the two pointers cross between the clocks, and they cross in Gray code, in which two neighboring numbers differ in one bit.

| Design | What it does |
| --- | --- |
| `gray_counter` | counts in binary and gives out the same count in Gray code, both from registers |
| `async_fifo` | stores up to `2 ** ADDR_BITS` words between a source on `in_clk` and a sink on `out_clk` |

`async_fifo` uses `synchronizer` and `bitwise_crossing` from the lab `clock-domain-crossing`. It is built for eight words of 8 bits with two registers in each synchronizer, and for four words of 4 bits with three. The tests send random words from a fast clock to a slow one and back, fill the memory to its last place, and measure how the round trip of the pointers limits the stream. With four places and three registers, the source has to wait in three of seven clocks.

A simulator has no metastability. The tests would therefore also pass if the pointers crossed in binary, and `test_gray_counter.py` checks on its own that one bit changes in every step.

Both designs have a planted fault, the same in both languages. The faulty `gray_counter` gives out the binary count. The faulty `async_fifo` compares the pointers wrongly and doesn't see that the memory is full.

`formal/asynchronous-fifo/order.sby` proves for four words of 2 bits, with two registers in each synchronizer, that every word comes out once, unchanged and in order, for any two clocks. It assumes that both resets last until both clocks have ticked and don't come back. It doesn't prove that a word arrives in the end, since a clock may stop, and the tests check that part. `bug_is_found.sby` runs the same proof on the faulty FIFO and expects a counterexample.

```bash
uv run tools/run.py asynchronous-fifo
```

To look at a transfer in Surfer, record the waves first:

```bash
WAVES=1 uv run tools/run.py asynchronous-fifo --stage sim
surfer build/asynchronous-fifo/async_fifo-ADDR_BITS3-WIDTH8-STAGES2/sim-icarus/async_fifo.fst
```
