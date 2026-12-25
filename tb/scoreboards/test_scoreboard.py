"""The stream arbiter against a scoreboard that predicts whose word comes next."""

import random

import cocotb
from bench import Bench, random_traffic
from scoreboard import ArbiterModel, Scoreboard


# listing:random
@cocotb.test(timeout_time=100, timeout_unit="us")
async def random_words(dut):
    """Sources that pause and a sink that stalls."""
    rng = random.Random(2026)
    scoreboard = Scoreboard(ArbiterModel(len(dut.in_valid)))
    bench = Bench(
        dut,
        pause=lambda: rng.choice([0, 0, 1, 5]),
        wish=lambda: rng.random() < 0.6,
        scoreboard=scoreboard,
    )
    await random_traffic(bench, rng)
    dut._log.info("%d words compared", scoreboard.compared)
    # end:random


# listing:prompt
@cocotb.test(timeout_time=100, timeout_unit="us")
async def one_clock_through(dut):
    """The sink never stalls, so each word leaves one clock after it entered."""
    rng = random.Random(2026)
    scoreboard = Scoreboard(ArbiterModel(len(dut.in_valid)), limit=10)
    bench = Bench(dut, pause=lambda: rng.choice([0, 0, 1, 5]), wish=lambda: 1, scoreboard=scoreboard)
    await random_traffic(bench, rng)
    # end:prompt
