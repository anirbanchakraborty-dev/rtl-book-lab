# Regressions

The traffic in rounds of the functional coverage lab, run in two sizes. The quick run is for every change, and the full run is for a change that is about to be shared. Both also run the directed test of the reset from the constrained random lab.

| Design in the lab | Test | What it is for |
| --- | --- | --- |
| `quick` | the seeds that reach every bin, in `test_quick.py` | must catch the nine single faults that the lab lists for the arbiter |
| `full` | twenty seeds, in `test_full.py` | also checks that the ranking still chooses the seeds of the quick run |

```bash
uv run tools/run.py regressions
uv run tb/regressions/failures.py build/regressions/full/bug-0-icarus
FIRST=100 uv run tools/run.py regressions --stage sim
```

The second command groups the failures of the design with two faults by what their messages say. The third gives the full run twenty fresh seeds, from 100 on. It is a partial run, so the record of the last complete one stays as it is.
