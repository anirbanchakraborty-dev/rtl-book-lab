# OSVVM: Randomization, Logging and Alerts

The random testbench of the synchronous FIFO, with the parts of the VHDL library OSVVM. The library draws the pauses and the words, writes the log, counts the checks for each part of the testbench and decides at the end whether the run passed. Two small programs show how often five of its functions draw each value and how the first draw follows the seed.

| File in `tb/osvvm-foundations/` | What it holds |
| --- | --- |
| `osvvm_bench.vhd` | the writer, the reader, the two checks and the end of the run |
| `random_tour.vhd` | 10,000 draws from 0 to 9 with each of five functions, counted |
| `first_draws.vhd` | the first three draws after eight neighboring seeds |

The FIFO comes from the lab of the synchronous FIFO, and the queue of the expected words from the lab of the protected types. The runner fetches OSVVM 2026.09 from GitHub, checks its checksum and compiles it once for NVC and once for GHDL. In GHDL this takes about half a minute the first time.

The same four faulty versions of the FIFO as in the lab of the protected types have to be caught.
