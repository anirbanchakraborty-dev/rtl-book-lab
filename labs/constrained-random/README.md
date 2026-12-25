# Constrained Random Stimulus

The stream arbiter is tested with random traffic from many seeds. The traffic stays inside limits, and weights decide how often each choice comes up.

| File | What it holds |
| --- | --- |
| `traffic.py` | the weights, and the functions that draw pauses, data, stalls and active inputs |
| `seeds.py` | the seeds of a sweep, or the one seed given as `SEED` |
| `test_plain.py` | the traffic of the scoreboard lab, without weights, once for each of 40 seeds |
| `test_weighted.py` | the weighted traffic, once for each of 20 seeds, and a directed test of the reset |

```bash
uv run tools/run.py constrained-random
SEED=7 uv run tools/run.py constrained-random --stage sim
```

There are three faulty versions of the arbiter in each language. One drops a word equal to the word before it, one gives up a word after 16 stalled clocks, and one keeps the turn when it is reset. The traffic without weights finds the first with one seed of the 40, and it never finds the second.
