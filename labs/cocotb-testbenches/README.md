# Your First cocotb Testbenches

`popcount8` and `popcount64` report how many of their input bits are 1. The first is tested on all 256 of its inputs. The second has 2^64, so it is tested on a random sample and on inputs chosen by hand. The faulty copies hold the running total in one bit too few, which gives a wrong count for a single input, the one whose bits are all 1.

```bash
uv run tools/run.py cocotb-testbenches
```
