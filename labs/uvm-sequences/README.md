# Sequences and Sequence Items

Five sequences describe which words are sent to the agent of the `uvm-agents` lab, and four tests differ only in the sequence they start. One sequence is made of others, and one runs two at the same time.

| File in `tb/uvm-sequences/` | What it holds |
| --- | --- |
| `stream_sequences.sv` | the base class and the counting, sparse, burst, mixed and crossing sequences |
| `sequence_tests.sv` | `sparse_test`, `steady_test`, `crossing_test` and `mixed_test` |
| `sequence_tb.sv` | the FIFO and the skid buffer, with a record of how full the FIFO became and of the first eight words |

The driver, the monitors and the environment are read from `tb/uvm-agents/`.

Two planted bugs in `hdl/bugs/uvm-sequences/` are mistakes in a sequence: one never calls `finish_item`, and one asks for a burst length that its class forbids. The faulty driver of the `uvm-agents` lab, a FIFO that ignores being full and the faulty skid buffer are run as well. The sparse test passes with the faulty driver and with the faulty FIFO, because it never fills the FIFO, and `steady_test` finds both.
