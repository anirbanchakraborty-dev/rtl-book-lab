# Portable stimulus

One file in the language of the Portable Stimulus standard describes the registers of the UART from the capstone, the operations on it and a scenario. The open tool pssc then runs the scenario through cocotb in four simulators, writes it as SystemVerilog classes for Verilator, and writes the operations as a driver in C. All three work on the same UART, whose outgoing line is tied back to its incoming line.

| File | What it holds |
| --- | --- |
| `tb/portable-stimulus/uart.pss` | The registers, the operations and the scenario |
| `tb/portable-stimulus/echo.pss` | A scenario that names the receiving only, so that the engine has to add the sending |
| `tb/portable-stimulus/address_map.pss` | Where the UART sits in the address space |
| `tb/portable-stimulus/engine_bus.py` | The bus as pssc's engine sees it: a pipe to the cocotb test |
| `tb/portable-stimulus/test_scenario.py` | The cocotb test at the other end of the pipe |
| `tb/portable-stimulus/scenario_tb.sv` | The testbench around the SystemVerilog classes that pssc wrote |
| `tb/portable-stimulus/firmware.c` | A short program in C on top of the driver that pssc wrote |
| `tb/portable-stimulus/test_firmware.py` | The cocotb test that turns each load and store of that program into a bus transfer |
| `tb/portable-stimulus/generated/` | What pssc wrote, in `sv` and `c` |
| `tools/pssc.py` | Installs pssc with a Python of its own, and writes the generated files again |

The planted bug is `taken_twice` from the capstone, in both languages: a read of the data register takes two bytes out of the queue in place of one. All three ways of running the test find it.

The first run downloads pssc and Python 3.12 into `build/`. One of the packages it needs, debug-mgr, has a macOS build for macOS 26 and later only.
