# UVVM: Bus Models and the Verification Component Framework

The synchronous FIFO tested with UVVM. One process gives the orders, and two ready-made verification components, one at the input and one at the output, move the pins at the same time.

| File in `tb/uvvm/` | What it holds |
| --- | --- |
| `bfm_demo.vhd` | the bus model called directly from one process, first to send and then to receive |
| `uvvm_bench.vhd` | the same bus model inside two verification components, with a check of the flags beside them |

The FIFO comes from the lab of the synchronous FIFO. The runner fetches UVVM 2026.12.17 from GitHub and compiles the parts that the testbench uses. This takes about two minutes the first time, most of it in GHDL.

`bfm_demo.vhd` passes with the eight words it sends. With the generic `WORDS` set to 9 it ends with an error, because one process cannot fill the FIFO and empty it at the same time.

The four faulty versions of the FIFO, the same as in the lab `osvvm-coverage`, have to be caught by `uvvm_bench.vhd`.
