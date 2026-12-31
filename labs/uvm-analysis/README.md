# Analysis Ports and Several Listeners

Three monitors watch the three links around the FIFO and the skid buffer of earlier labs, and each reports a word once through its analysis port. Two comparers, two pause meters and a coverage collector listen to them.

| File in `tb/uvm-analysis/` | What it holds |
| --- | --- |
| `link_parts.sv` | the monitor with its analysis port, and an agent |
| `listeners.sv` | the pause meter, the coverage collector and the comparer with two inputs |
| `link_envs.sv` | the environment, whose connect phase lists who listens to whom |
| `link_tests.sv` | `sparse_test` and `steady_test` |
| `link_tb.sv` | the FIFO, the skid buffer and the three links |

The sequences are read from `tb/uvm-sequences/`.

Three planted bugs in `hdl/bugs/uvm-analysis/` are mistakes in the testbench: a monitor that uses one object for all words, a coverage collector that changes the item it was given, and a collector that nobody connected. A FIFO that ignores being full and the faulty skid buffer are run as well.
