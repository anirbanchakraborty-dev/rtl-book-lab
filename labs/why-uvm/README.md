# Why UVM Exists

A library of about 130 lines that settles, in the smallest possible way, what UVM settles for whole teams: a tree of named parts that are built and started in a fixed order, parts that can be replaced from outside, a shelf for shared things, graded messages and a common end of the run. Two tests of the FIFO are built on it. The design is `fifo` from the lab `synchronous-fifo`.

| File in `tb/why-uvm/` | What it shows |
| --- | --- |
| `tiny_lib.sv` | the library: `part`, `recipe_book` and `shelf` |
| `fifo_parts.sv` | the parts of a FIFO testbench, and a plain test |
| `bursty.sv` | a second test, which replaces two parts without editing them |
| `tiny_tb.sv` | the FIFO, two streams, the list of recipes and the choice of a test |

The interface and the item come from the lab `layered-testbench`, and drawing the items needs the solver `z3`. The numbers drawn may differ with another version of Verilator or z3.
