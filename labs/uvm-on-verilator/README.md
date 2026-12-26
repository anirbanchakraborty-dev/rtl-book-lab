# UVM on Verilator

The first programs of the book that use the real UVM library. One of them only prints a message, and it shows that the library, the compiler and the runner work together on this machine. The other checks the FIFO with two small tests, which are chosen by name when the program starts. The design is `fifo` from the lab `synchronous-fifo`.

| File in `tb/uvm-on-verilator/` | What it shows |
| --- | --- |
| `hello_tb.sv` | the smallest UVM program: one test and one message |
| `fifo_tests.sv` | a base class with the wires, the time limit and two tasks, and two tests that extend it |
| `fifo_uvm_tb.sv` | the module around them: clock, reset, the FIFO and its two streams |

The first run downloads UVM once, checks it and keeps it under `build/`. Every program compiles the whole library, so this lab takes minutes and not seconds. The option `--fast` leaves the UVM programs out.

The interface comes from the lab `layered-testbench`.
