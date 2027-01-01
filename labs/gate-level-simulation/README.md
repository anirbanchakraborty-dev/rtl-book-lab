# Simulating the Netlist

The tests of the UART peripheral run on the netlists that Yosys makes of it, once in plain gates and once in the cells of an iCE40, for the SystemVerilog and for the VHDL version. The tests use the ports only, watch the outputs for unknown values, and look at the line before the first reset.

| File | What it holds |
| --- | --- |
| `hdl/sv/gate-level-simulation/uart_tx.sv`, `hdl/vhdl/gate-level-simulation/uart_tx.vhd` | The transmitter, with a register that holds the opposite of the frame, so that a flip-flop starting at 0 keeps the line quiet |
| `tb/gate-level-simulation/test_netlist.py` | The test before the reset, the register test without its back door, and the tests of the peripheral with a watch on the outputs |
| `hdl/bugs/gate-level-simulation/no_state_reset.sv`, `.vhd` | A receiver whose state register isn't reset |

The rest of the design and the two agents are those of `capstone-build`, `uart`, `apb-registers` and `synchronous-fifo`.

Both planted bugs pass every test on the source and are caught in the gates only. The receiver without its reset fails in the plain gates, whose flip-flops start with an unknown value, and in the cells of the iCE40, where no state holds after power-up. The transmitter of the `uart` lab is the second bug: in the cells of the iCE40 it holds the line low until the first clock edge of the reset.
