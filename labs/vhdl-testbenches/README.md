# A Self-Checking VHDL Testbench

A testbench in plain VHDL for the synchronous FIFO, without any library beyond the standard ones. A text file holds one word in each line, together with the pauses before the word goes in and before it comes out. One process writes the words, another reads them, and both follow the same file. A second small program shows the race between a signal and a clock that is copied.

| File in `tb/vhdl-testbenches/` | What it holds |
| --- | --- |
| `script.txt` | 24 words with their pauses, and comments |
| `fifo_script.vhd` | a record for one line of the script, and the procedure that reads the next one |
| `fifo_bench.vhd` | the clock, the procedures `put` and `get`, the writer, the reader, a check of the flags and a time limit |
| `late_clock.vhd` | a register that is read through the clock and through a copy of the clock |

The FIFO comes from the lab of the synchronous FIFO.

Four faults are planted. The FIFO writes a word although it is full, it never becomes ready again after it was full, or it writes a word over an older one. In the fourth version the testbench itself keeps the design in reset, and only the time limit ends the run.
