# Configuration and the Factory

Four tests share one environment, the one of the `uvm-analysis` lab. Three of them exchange a part of it through UVM's factory, and one also hands settings to the new part through the configuration database. The environment itself is not changed.

| File in `tb/uvm-config-factory/` | What it holds |
| --- | --- |
| `stream_if.sv` | the link, whose rule reports through UVM instead of stopping the simulation |
| `swapped_parts.sv` | an item without idle cycles, a driver that breaks the rule, a taker that works in bursts with its settings, a comparer with a time limit, and a report catcher |
| `swap_tests.sv` | `plain_test`, `eager_test`, `pulse_test` and `hasty_test` |
| `swap_tb.sv` | the FIFO, the skid buffer and the three links |
| `swap_driver.vhd` | the same idea in VHDL: two architectures and two configurations |

The parts, the environment and the listeners are read from `tb/uvm-analysis/`, the items from `tb/uvm-agents/` and the sequences from `tb/uvm-sequences/`.

Two of the six planted bugs are in the FIFO: one ignores being full, and one holds back a single word. The other four are mistakes in the testbench: a rule that never speaks, a driver built with `new`, and two misspelled paths. The runner covers the SystemVerilog part. The VHDL file is run by hand in NVC or GHDL.
