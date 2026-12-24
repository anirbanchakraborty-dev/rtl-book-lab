# Hierarchy and Integration

One divider that serves several sources. The design writes almost no logic of its own. It connects three designs from earlier chapters: the stream arbiter chooses the next request, the serial divider works on it, and the FIFO keeps the answers until the reader takes them. The one new register remembers which source asked, because the divider does not carry that number along.

- `shared_divider` has `2**SOURCE_BITS` sources, each with its own valid, ready and pair of numbers. An answer leaves with the number of the source that asked for it. `WIDTH` sets the width of the numbers and `ADDR_BITS` the depth of the queue of answers.

The tests keep a list of the requests that the design has taken and compare each answer with the oldest one. The proof in `formal/hierarchy-and-integration/` asks for the same thing in every situation: at two bits, with two sources and a queue of two places, each answer belongs to the oldest open request, and its quotient and remainder are right.

The planted fault takes the number of the source straight from the arbiter instead of from the register. Every test finds it, because every test uses more than one source. A test that uses source 0 alone passes on it.

Run everything with:

```bash
uv run tools/run.py hierarchy-and-integration
```

To look at the requests and the answers in Surfer, record the waves first:

```bash
WAVES=1 uv run tools/run.py hierarchy-and-integration --stage sim
surfer build/hierarchy-and-integration/shared_divider-SOURCE_BITS1-WIDTH8-ADDR_BITS2/sim-icarus/shared_divider.fst
```
