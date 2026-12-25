# Verification Plans

The stream arbiter of the [arbiters lab](../arbiters/README.md), tested by two plans. The first plan lists four features and one directed test for each. The second plan adds the rules that hold on every clock, random traffic, and a record of the situations that the traffic has reached.

| File in `tb/verification-plans/` | What it holds |
| --- | --- |
| `test_first_plan.py` | the four directed tests, and a fifth that states which situations they never reach |
| `coverage_record.py` | the list of situations and the code that counts them |
| `rules.py` | a model of the turns, written from the rule, and the checks of the second plan |
| `test_stream_arbiter.py` | random traffic that is judged by the rules |
| `test_copied_model.py` | the same traffic, judged by a model that was copied from a faulty design |

```bash
uv run tools/run.py verification-plans
```

There are three faulty versions of the arbiter in each language. The first plan passes on all three, and the lab runs it on them to show that. The second plan finds all three. The copied model agrees with the design it was copied from, so its test passes on a faulty arbiter.
