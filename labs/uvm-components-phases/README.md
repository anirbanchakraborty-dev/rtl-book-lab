# Components and Phases

The FIFO's test is divided into UVM components: a sender, a taker, two monitors and a comparer, held together by two agents and an environment. A second, small testbench without a design writes down the order in which the library calls the phases of its components.

| File in `tb/uvm-components-phases/` | What it holds |
| --- | --- |
| `fifo_env.sv` | the components, from `word_sender` up to `fifo_environment` |
| `fifo_env_tests.sv` | the base class of the tests, `short_test` with 20 words and `long_test` with 2000 |
| `fifo_env_tb.sv` | the module with the FIFO, which hands each agent its interface and starts the test |
| `phase_tests.sv` | the components that keep a diary, and `order_test`, which checks the order |
| `phase_tb.sv` | the module that starts `order_test` |

The three planted bugs in `hdl/bugs/uvm-components-phases/` are mistakes in the testbench: the comparer gets its two mailboxes the wrong way round, the test raises no objection, and the test drops its objection after the first word. Two faulty FIFOs from earlier labs are run as well, and one of them passes the short test and is caught by the long one only.
