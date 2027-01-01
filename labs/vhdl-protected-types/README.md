# Protected Types and Random Stimulus

A random testbench in plain VHDL for the synchronous FIFO, without any library beyond the standard ones. Three protected types hold what several processes share: the count of the errors, the random numbers and the words that are still inside the FIFO. The same seed gives the same run in NVC and in GHDL. Two small programs show the traps of the random numbers.

| File in `tb/vhdl-protected-types/` | What it holds |
| --- | --- |
| `shared_parts.vhd` | the protected types `error_counter`, `random_source` and `word_queue` |
| `random_bench.vhd` | the writer and the reader with random pauses, the scoreboard, a check of the flags and the end of the run |
| `uniform_demo.vhd` | rounding against cutting off, and the first numbers of neighboring seeds |
| `one_source.vhd` | two processes that draw from one source at the same edge, which gives different results in NVC and GHDL |

The FIFO comes from the lab of the synchronous FIFO.

Four faulty versions of the FIFO have to be caught. One takes a word although it is full, one never says ready again after it was full, one forgets to count a word after 32 cycles with a word on both sides, and one writes a waiting word over the oldest one. They come from the labs of the Python testbench and of the plain VHDL testbench.
