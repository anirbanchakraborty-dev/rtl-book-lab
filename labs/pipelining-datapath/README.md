# Pipelining a Datapath

Registers can cut a large calculation into stages, so that a new pair of numbers starts in every clock while the pairs before it are still on their way. The lab holds two designs in SystemVerilog and VHDL, each with a valid/ready handshake on both sides.

| Design | What it does |
| --- | --- |
| `pipelined_multiplier` | multiplies in several stages, and each stage handles some bits of the second number |
| `multiply_accumulate` | multiplies with the same pipeline and adds the products of a list, which ends with `in_last` |

The multiplier is built for 8 bits with four stages, and for 4 bits with two stages and with one. The number of stages has to divide the number of bits. The tests check that a product leaves in every clock, that nothing is lost when both sides pause at random, that all stages stand still while the sink waits, and that a reset empties them. The tests of `multiply_accumulate` check the sum of short and long lists, also with pauses, and the time for a long list.

The planted faults are the same in both languages. The faulty `pipelined_multiplier` uses the newest first number in every stage, so a product mixes two pairs. The faulty `multiply_accumulate` has one more register in the loop of the running sum, so an addition starts before the last one has arrived.

`formal/pipelining-datapath/products.sby` proves for 4 bits and two stages that every product is right and leaves in order, for every pattern of pauses. `bug_is_found.sby` tries the same proof with the faulty multiplier and has to find a case that breaks it.

```bash
WAVES=1 uv run tools/run.py pipelining-datapath --stage sim
surfer build/pipelining-datapath/pipelined_multiplier-WIDTH8-STAGES4/sim-icarus/pipelined_multiplier.fst
```
