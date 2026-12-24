# Arbiters

Several sources ask for one sink, and an arbiter chooses which of them is served. The lab holds three designs in SystemVerilog and VHDL.

| Design | What it does |
| --- | --- |
| `fixed_arbiter` | grants the request with the lowest number, without a register |
| `round_robin` | remembers the last winner and starts the next search after it |
| `stream_arbiter` | joins four valid/ready inputs into one output, with `round_robin` inside |

`fixed_arbiter` is tested with every pattern of requests, for four and for seven lines. `round_robin` is compared with a model in Python, for four and for five lines. The test of `stream_arbiter` has one source for each input. It checks that no word is lost, repeated or changed, that an offer stays the same while it waits, that busy inputs get equal shares, and that an input alone gets every clock.

The planted faults are the same in both languages. The faulty `fixed_arbiter` lets the highest request win. The faulty `round_robin` keeps the last winner among the lines that come first, so the same line wins again. The faulty `stream_arbiter` has no output register, so its offer can change while the sink makes it wait.

`formal/arbiters/nobody_waits_long.sby` proves for `round_robin` that at most three other lines are served while a line keeps asking. `fixed_can_starve.sby` and `bug_is_found.sby` try the same with `fixed_arbiter` and with the faulty `round_robin`, and each has to find a sequence that breaks the rule.

```bash
WAVES=1 uv run tools/run.py arbiters --stage sim
surfer build/arbiters/stream_arbiter/sim-icarus/stream_arbiter.fst
```
