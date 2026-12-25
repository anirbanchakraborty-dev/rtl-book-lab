# Debugging

A faulty turn register makes four of the twenty random tests fail. The lab follows one of them from its message to the wrong line, turns it into a short directed test, and shows a repair that is right for four inputs and wrong for eight.

| Design in the lab | Test | What it is for |
| --- | --- | --- |
| `stream_arbiter` | the weighted traffic, in `test_told.py` | a failure also prints the last accepted words and who offered one |
| `turn_order` | two directed tests, in `test_turn_order.py`, for four and eight inputs | the failure made small, and the same case for every input |

```bash
uv run tools/run.py debugging
WAVES=1 SEED=16 uv run tools/run.py debugging --stage bug
```

The second command runs the faulty arbiters with one seed and records waves. The message is in `build/debugging/stream_arbiter/bug-0-icarus/log.txt`, and the recording beside it opens with `surfer build/debugging/stream_arbiter/bug-0-icarus/stream_arbiter.fst`.
