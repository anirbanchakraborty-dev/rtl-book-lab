"""The weighted random traffic again, with a scoreboard that tells more when it fails."""

import random

import cocotb
from bench import Bench
from scoreboard import ArbiterModel
from seeds import seeds
from stream import Word
from telling import TellingScoreboard
from traffic import PAUSE, SinkWishes, active_inputs, next_data, pick


# listing:told
@cocotb.test(timeout_time=200, timeout_unit="us")
@cocotb.parametrize(seed=seeds(20))
async def told_words(dut, seed):
    """The traffic of the weighted test. Only the message of a failure is longer."""
    rng = random.Random(seed)
    sink = SinkWishes(rng)
    model = ArbiterModel(len(dut.in_valid))
    scoreboard = TellingScoreboard(model)
    bench = Bench(dut, pause=lambda: pick(rng, PAUSE), wish=sink.wish, scoreboard=scoreboard)
    # end:told
    await bench.start()
    active = active_inputs(rng, len(bench.drivers))
    for i in active:
        data = 0
        for _ in range(60):
            data = next_data(rng, len(dut.out_data), data)
            bench.drivers[i].todo.put_nowait(Word(i, data))
    await bench.drain(60 * len(active))
