# A UART peripheral

The transmitter and receiver of the `uart` lab behind an APB port. Two queues of 16 bytes let a program hand over several bytes at once, and an interrupt tells it when something has happened. The tests reach the design from both sides: one agent drives the bus, another one drives the serial line, and a scoreboard compares what goes in at one side with what comes out at the other.

| File | What it holds |
| --- | --- |
| `hdl/sv/capstone-build/uart_registers.sv`, `hdl/vhdl/capstone-build/uart_registers.vhd` | The register map: interrupt enables, speed, status, data and identity |
| `hdl/sv/capstone-build/apb_uart.sv`, `hdl/vhdl/capstone-build/apb_uart.vhd` | The peripheral: port, registers, two queues, transmitter and receiver |
| `tb/capstone-build/uart.toml` | The description of the registers for the register tests |
| `tb/capstone-build/uart_agent.py` | The agent for the serial line, with a monitor on each wire |
| `tb/capstone-build/uart_env.py` | The environment and its scoreboard |
| `tb/capstone-build/test_apb_uart.py` | Five tests |

The queues come from the `synchronous-fifo` lab, the port from `apb-registers`, the transmitter and the receiver from `uart`, and the synchronizer from `clock-domain-crossing`. The APB agent is the package of the `apb-verification-component` lab, and the register tests are those of `register-models`. All of them are used as they are.

Four bugs are planted in each language. A write of 0 to STATUS clears the sign that a byte was lost, a read from any address takes a byte out of the receive queue, a lost byte goes unnoticed while the transmitter is at work, and a framing error is forgotten while the transmitter is at work.
