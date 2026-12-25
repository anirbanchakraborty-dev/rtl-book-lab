"""The traffic of the scoreboard chapter, once for each of forty seeds."""

import random

import cocotb
from bench import Bench, random_traffic
from scoreboard import ArbiterModel, Scoreboard
from seeds import seeds


# listing:plain
@cocotb.test(timeout_time=100, timeout_unit="us")
@cocotb.parametrize(seed=seeds(40))
async def plain_words(dut, seed):
    """Every word is as likely as every other, and so is a stalled clock in every place."""
    rng = random.Random(seed)
    bench = Bench(
        dut,
        pause=lambda: rng.choice([0, 0, 1, 5]),
        wish=lambda: rng.random() < 0.6,
        scoreboard=Scoreboard(ArbiterModel(len(dut.in_valid))),
    )
    await random_traffic(bench, rng)
    # end:plain
