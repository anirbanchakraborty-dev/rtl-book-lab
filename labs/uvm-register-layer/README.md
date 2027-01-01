# The UVM Register Layer

The timer's registers in the register model of UVM, once in SystemVerilog and once in Python. The tests read and write registers by their names, a predictor keeps the model equal to what was seen on the bus, and a back door looks at the registers inside the design.

| File | What it holds |
| --- | --- |
| `tb/uvm-register-layer/timer_regs.sv` | The register classes, the block with its map, and the adapter |
| `tb/uvm-register-layer/apb_if.sv`, `apb_parts.sv` | The bus, and a small agent for it |
| `tb/uvm-register-layer/layer_tests.sv`, `layer_tb.sv` | The environment with its predictor, the tests, and the top of the bench |
| `tb/uvm-register-layer/doors.vlt` | Tells Verilator which registers the back door needs |
| `tb/uvm-register-layer/register_layer.py` | The adapter, the predictor, the back door and the block for pyuvm |
| `tb/uvm-register-layer/test_register_layer.py` | The tests in Python |

The timer is read from `hdl/*/apb-registers/`, the description of its registers from `tb/register-models/timer.toml`, and the Python agent from `tb/apb-verification-component/`.

The four planted faults are those of the lab on register models. In `wrong_reset` the period starts from `00ff` after a reset. In `missing_bit` bit 15 of the period is not stored. In `two_registers` a write to STATUS reaches the lower byte of the period as well. In `swapped_bytes` the two bytes of the period are exchanged, on a write and again on a read.

GHDL keeps a value that a test sets directly for longer than the other simulators do, so the Python test leaves that step out there.
