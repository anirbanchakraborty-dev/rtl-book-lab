# Reference Models and Scoreboards

The stream arbiter is tested by comparing every word at its output with a word that a model of the arbiter predicts. The comparison runs while the test runs, so that a fault is reported at the first wrong word.

| File | What it holds |
| --- | --- |
| `scoreboard.py` | the reference model, the scoreboard, and a scoreboard that leaves the order of the inputs open |
| `bench.py` | the testbench, which carries the words of all monitors to the scoreboard |
| `test_scoreboard.py` | random traffic with a sink that stalls, and with a sink that never stalls |
| `test_per_input.py` | the same traffic with the scoreboard that knows the order of each input only |

```bash
uv run tools/run.py scoreboards
```

There are five faulty versions of the arbiter in each language. The scoreboard with the model finds all five. The other scoreboard finds the lost word and the repeated word, and it passes on the two arbiters that give turns wrongly and on the one that delivers every word a clock late.
