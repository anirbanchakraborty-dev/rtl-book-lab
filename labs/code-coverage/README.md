# Code Coverage

The simulators count which lines, branches, conditions and bits of the stream arbiter a test exercises. Three of the five designs in this lab are faulty and their tests pass, which shows what the counts can and can't say.

| Design in the lab | Test | What its coverage shows |
| --- | --- | --- |
| `stream_arbiter` | the weighted traffic | every line, branch and condition that can be reached |
| `one_input` | three words on one input, in `test_one.py` | every line, but only part of the branches and conditions |
| `one_input_lost` | the same three words, on an arbiter that loses words | every line, although the design is faulty |
| `plain_long_stall` | the plain traffic, on an arbiter that drops a word after a long stall | one condition that never came up, which is the fault's own |
| `weighted_turn_slept` | the weighted traffic, on an arbiter that forgets its turn after a quiet spell | every line, branch and condition, although the design is faulty |

```bash
uv run tools/run.py code-coverage
uv run tools/run.py code-coverage --stage coverage
```

Verilator's marked source is in `build/code-coverage/<design>/coverage-verilator/annotated/`, and NVC's pages are in `build/code-coverage/<design>/coverage-nvc/report/`. Open `index.html` there in a browser.
