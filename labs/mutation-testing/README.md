# Testing the Testbench

A program plants 200 small faults in the synchronous FIFO, one at a time, and runs a test against each. A fault that the test does not notice is compared with the good design by a proof, which says whether the test missed something or there was nothing to notice.

| File | What it holds |
| --- | --- |
| `tools/mutants.py` | Plants the faults with Yosys, runs the test against each, and sorts the results |
| `formal/mutation-testing/same_fifo.sv` | The rule that two FIFOs given the same inputs answer alike |
| `tb/mutation-testing/test_first.py` | A short test: five words in, five words out |
| `tb/mutation-testing/test_second.py` | The same test, and one that fills and empties the FIFO twice |

The FIFO is read from `hdl/sv/synchronous-fifo` and `hdl/vhdl/synchronous-fifo`, and the random test from `tb/synchronous-fifo`.

Each test has a known number of mutants that it misses, written in `lab.toml`, and the run fails when the count differs. The second test must also find the two faults at the full FIFO in `hdl/bugs`, and the random test the FIFO that loses count after a long streak, which the second test does not find.
