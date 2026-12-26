# A Layered Testbench by Hand

A testbench for the FIFO made of classes with one duty each, and four tests that differ only in the items they ask for. The design is `fifo` from the lab `synchronous-fifo`.

| File in `tb/layered-testbench/` | What it shows |
| --- | --- |
| `stream_if.sv` | the wires of a stream, sampled at the clock edge, and the rule that an offered word is held |
| `stream_parts.sv` | the item and the classes that know a stream but no design: generator, source, sink and monitor |
| `fifo_env.sv` | the scoreboard, the checker of the level, the environment that joins the parts, and the tests |
| `layered_tb.sv` | the FIFO, two streams and the choice of a test |

The covergroups come from the lab `covergroups`, and drawing the items needs the solver `z3`. The numbers drawn may differ with another version of Verilator or z3.

```bash
uv run tools/run.py layered-testbench
build/layered-testbench/layered_tb/bench/work/layered_tb +test=stream
```
