# Objects and Transactions

The word that travels through the FIFO becomes a UVM object that can copy, compare and print itself. This lab has no design. Its tests check the object, and one of them measures what each copy and comparison costs.

| File in `tb/uvm-transactions/` | What it holds |
| --- | --- |
| `fifo_items.sv` | `fifo_item` with its methods written by hand, `macro_item` with the same methods from UVM's field macros, and `fifo_burst`, which holds a queue of items |
| `item_tests.sv` | `object_test`, `burst_test` and `cost_test` |
| `items_tb.sv` | the module that starts the chosen test |
| `cpu_time.cc` | one C++ function that reads the processor time, called from `cost_test` |

Each of the three planted bugs, in `hdl/bugs/uvm-transactions/`, is a mistake in one method: a copy that forgets a field, a copy of a burst that shares its items, and a comparison that compares nothing. They are whole copies of `fifo_items.sv` with one change each.

`cost_test` checks nothing. Its times depend on the machine, so they are printed and not compared.
