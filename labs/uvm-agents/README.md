# Drivers, Monitors and Agents

One agent for any link with `valid` and `ready` is written once and used four times, around a FIFO that feeds a skid buffer. It can send words, take them, or only watch, and it receives the words it sends from outside through a sequencer.

| File in `tb/uvm-agents/` | What it holds |
| --- | --- |
| `stream_items.sv` | `stream_item`, one word on its way through a link |
| `stream_parts.sv` | the driver, the taker, the monitor and the agent that holds them |
| `chain_tests.sv` | the comparer, the environment around the two blocks, `counting_test` and `random_test` |
| `chain_tb.sv` | the module with the FIFO, the skid buffer and the three links between them |

Three planted bugs in `hdl/bugs/uvm-agents/` are mistakes in the testbench: a driver that ignores `ready`, a driver that never reports an item as finished, and an agent that drives a link where it should only watch. The faulty FIFO and the faulty skid buffer of earlier labs are run as well.
