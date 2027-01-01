# A UART Transmitter and Receiver

Two devices exchange bytes over a wire without sharing a clock. The transmitter frames each byte with a start bit and a stop bit, and the receiver finds the start bit and looks at the middle of every bit after it. The tests use a model of the other end that counts nanoseconds and knows no clock, so they can also make its bits a few percent too long or too short.

| File | What it holds |
| --- | --- |
| `hdl/sv/uart/`, `hdl/vhdl/uart/` | The tick generator, the transmitter, the receiver and the block that joins them, in both languages |
| `tb/uart/uart_line.py` | The other end of the line |
| `tb/uart/test_uart.py` | Five tests: the transmitter, a loopback, a sweep over the length of a bit, a missing stop bit and short dips of the line |
| `hdl/bugs/uart/` | Four planted faults in both languages |

The receiver takes its synchronizer from `hdl/sv/clock-domain-crossing/` and `hdl/vhdl/clock-domain-crossing/`.

One fault makes the stop bit too short, and the loopback doesn't notice it. Another one looks at each bit too early. The other two forget to check the start bit a second time, or to wait for a quiet line after a frame without a stop bit.
