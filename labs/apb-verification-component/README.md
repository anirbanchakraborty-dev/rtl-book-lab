# A Reusable APB Agent

This lab turns the APB agent of the timer into a package that knows nothing about any design. Two designs use the package without a change to it: the timer, and a mailbox with two APB buses between two programs.

| File | What it holds |
| --- | --- |
| `tb/apb-verification-component/apb_vc/config.py` | The settings in which two APB buses can differ |
| `tb/apb-verification-component/apb_vc/item.py` | The transfer |
| `tb/apb-verification-component/apb_vc/parts.py` | The driver, the monitor and the coverage |
| `tb/apb-verification-component/apb_vc/checker.py` | The rules of the bus, looked at in every cycle |
| `tb/apb-verification-component/apb_vc/agent.py` | The agent, and a shortcut for single reads and writes |
| `tb/apb-verification-component/test_timer.py` | The register tests of the timer over the package |
| `tb/apb-verification-component/test_mailbox.py` | Three tests of the mailbox, one of which tests the checker itself |
| `hdl/*/apb-verification-component/apb_mailbox.*` | The mailbox: two sides and two FIFOs |
| `hdl/*/apb-verification-component/mailbox_side.*` | The registers of one side |

The timer is read from `hdl/*/apb-registers/`, the FIFO from `hdl/*/synchronous-fifo/`, and the description of the timer's registers with its tests from `tb/register-models/`.

Four faults are planted in the mailbox in each language. In `taken_twice` a read takes a word in the setup phase already, and another one in the access phase. In `early_error` the error is high in the setup phase already. In `no_answer` a write to a full box gets no answer until there is room. In `crossed_status` STATUS gives its two bits in the wrong order.
