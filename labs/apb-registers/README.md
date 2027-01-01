# A Register Interface with APB

A timer with five registers that a program reaches over the APB bus. One register is read and written, two are read only, one is cleared by writing a one, and one switches the timer and its interrupt on.

| File | What it holds |
| --- | --- |
| `hdl/*/apb-registers/apb_port` | Turns a transfer on the bus into a write of one cycle or a stored read |
| `hdl/*/apb-registers/timer_registers` | The register map |
| `hdl/*/apb-registers/timer_core` | The counter |
| `hdl/*/apb-registers/apb_timer` | The three parts connected |
| `tb/apb-registers/apb_agent.py` | A pyuvm agent for the bus, with a driver and a monitor |
| `tb/apb-registers/test_apb_timer.py` | The model, the scoreboard and four tests |
| `formal/apb-registers/apb_contract` | The rules of the bus, for either side, in SystemVerilog and in PSL |
| `formal/apb-registers/timer_proof.sv` | A copy of the period kept from the bus alone, and the errors |
| `formal/apb-registers/event_proof.sv` | No event of the timer is lost |

Four faults are planted in each language. In `lost_event` the event is lost when the program clears the flag in the same cycle. In `strobe_ignored` the upper byte of the period is written although its strobe is low. In `setup_write` a write acts in the setup phase already, and again in the access phase. In `silent_refusal` a read from an address without a register gives no error.
