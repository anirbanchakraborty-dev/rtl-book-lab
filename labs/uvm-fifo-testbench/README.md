# A complete UVM testbench

A testbench in UVM for the synchronous FIFO. Most of its parts come from the earlier UVM labs: the agent, the sequences, the comparer and the watch for standing traffic. New are a driver that behaves like a receiver with pauses, a check of `in_ready` and `out_valid` against the number of words inside, and four tests that differ only in the items the factory makes.

| File | What it holds |
| --- | --- |
| `tb/uvm-fifo-testbench/paced_items.sv` | Items with short, long and no pauses, and the sequence that sends them |
| `tb/uvm-fifo-testbench/fifo_parts.sv` | The driver for the output side and the check of the two flags |
| `tb/uvm-fifo-testbench/fifo_envs.sv` | The environment with an agent on each side of the FIFO |
| `tb/uvm-fifo-testbench/fifo_tests.sv` | The tests with mixed traffic, no pauses, a slow receiver and a slow sender |
| `tb/uvm-fifo-testbench/fifo_uvm_tb.sv` | The top module with the clock, the reset, the links and the FIFO |

The FIFO comes from `hdl/sv/synchronous-fifo/`, the interface from the layered testbench, the coverage from the lab on covergroups, and the other parts from the labs on agents, sequences, analysis ports and debugging.

Four faulty copies of the FIFO are built with the same testbench. In one the counter runs below zero, in one a full FIFO accepts another word, in one `in_ready` never rises again after the FIFO has been full, and in one a word is lost from the count after 32 busy cycles in a row. The last fault is found only by the test without pauses.
