# Register Models

The register map of the timer, written down once in a file. Four tests are derived from it, and so are a C header and a table for the documentation.

| File | What it holds |
| --- | --- |
| `tb/register-models/timer.toml` | The registers of the timer, with their fields, access types and reset values |
| `tb/register-models/register_model.py` | The model of a register and of a block, and the four tests |
| `tb/register-models/test_timer_registers.py` | The model connected to the timer and its APB agent |
| `tb/register-models/export.py` | Prints the C header and the table |

The timer itself is read from `hdl/*/apb-registers/`, and the agent for its bus from `tb/apb-registers/`.

Four faults are planted in each language. In `wrong_reset` the period starts from `00ff` after a reset. In `missing_bit` bit 15 of the period is not stored. In `two_registers` a write to STATUS reaches the lower byte of the period as well. In `swapped_bytes` the two bytes of the period are exchanged, on a write and again on a read.

GHDL keeps a value that a test sets directly for longer than the other simulators do, so the test leaves that step out there.
