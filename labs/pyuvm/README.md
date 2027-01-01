# UVM in Python

The testbench of the `uvm-fifo-testbench` lab, written a second time in Python with pyuvm. The same file tests the FIFO in SystemVerilog, on Verilator and Icarus, and its twin in VHDL, on NVC and GHDL.

| Region of `tb/pyuvm/test_fifo_uvm.py` | What it holds |
| --- | --- |
| `items` | the item with its idle cycles, an eager and a slow one, and the sequence |
| `drivers` | a base class and the drivers of both sides |
| `monitor` | one monitor class for both sides, and the agent |
| `comparer` | the check that every word comes out unchanged and in order |
| `level` | the check of ready and valid in every cycle, and the count of the moves |
| `env` | the environment |
| `tests` | a random test, a stream without pauses, a slow reader and a slow writer |

The design is read from `hdl/sv/synchronous-fifo/` and `hdl/vhdl/synchronous-fifo/`.

Three planted bugs come in both languages: the FIFO ignores being full, it stays full for ever, or a long streak of moves in both directions upsets it. The VHDL copies are in `hdl/bugs/pyuvm/`, and the SystemVerilog copies come from earlier labs.
