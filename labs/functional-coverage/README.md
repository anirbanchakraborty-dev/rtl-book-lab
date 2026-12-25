# Functional Coverage

The stream arbiter is tested with random traffic, and a record shows which situations the traffic has reached. The weighted traffic of the lab before this one leaves four situations out. Traffic in rounds reaches them, and a fault appears that the first traffic misses.

| File | What it holds |
| --- | --- |
| `bins.py` | a coverpoint with its bins, and the cross of two coverpoints |
| `arbiter_coverage.py` | what the tests of the arbiter should reach, how it is sampled, and the total over a sweep |
| `covered.py` | one run of the testbench with its own coverage |
| `test_before.py` | the weighted traffic for 20 seeds. The last test expects its goal to be missed |
| `test_rounds.py` | traffic in rounds with silence between them, for 20 seeds. The last test checks that every bin is reached |
| `covered_arbiter.sv`, `test_covergroup.py` | one cross as a SystemVerilog covergroup, compared with the Python record. Only Verilator runs it |

```bash
uv run tools/run.py functional-coverage
SEED=4 uv run tools/run.py functional-coverage --stage sim
```

With `SEED` set, the tests of the goals are skipped, because the goals are set for the whole sweep.

There is one faulty version of the round-robin arbiter in each language. It forgets whose turn it is after eight clocks without a request. The fault shows when at least two inputs then ask in the same clock.
