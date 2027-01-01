# AXI4-Lite

The timer of the APB chapter behind a second bus. AXI4-Lite splits a transfer over five channels, and the data of a write may arrive before its address. One block collects the halves, lets one write or read at a time reach the registers, and holds the answers. The registers and the counter are used without a change.

| File | What it holds |
| --- | --- |
| `hdl/sv/axi4-lite/axil_port.sv`, `hdl/vhdl/axi4-lite/axil_port.vhd` | The five channels on one side, the register block on the other |
| `hdl/sv/axi4-lite/axil_timer.sv`, `hdl/vhdl/axi4-lite/axil_timer.vhd` | The timer with this port |
| `tb/axi4-lite/axil_agent.py` | A driver with one task for each channel, and a monitor that checks the rules |
| `tb/axi4-lite/test_axil_timer.py` | Three tests, and the judge that knows which values a read may return |
| `formal/axi4-lite/axil_channel.sv`, `formal/axi4-lite/axil_channel.vhd` | The rules of one channel, proved or taken for granted |
| `formal/axi4-lite/port_proof.sv`, `formal/axi4-lite/port_proof.vhd` | The rules between the channels, with any register block behind the port |

The registers and the counter are read from `hdl/*/apb-registers/`, the register model from `tb/uvm-register-layer/`, and its description from `tb/register-models/timer.toml`.

Four faults are planted in the port. In `early_response` a write is answered as soon as its address has arrived. In `short_response` the answer to a write is shown for one cycle only, whether it is taken or not. In `lost_address` a second address is accepted and replaces one that still waits for its data. In `replaced_read` a new read does not wait until the answer before it has been taken.
