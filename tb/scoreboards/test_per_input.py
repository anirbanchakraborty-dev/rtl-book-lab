"""The same traffic against a scoreboard that knows the order of each input only."""

import random

import cocotb
from bench import Bench, random_traffic
from scoreboard import PerInputScoreboard


@cocotb.test(timeout_time=100, timeout_unit="us")
async def random_words(dut):
    rng = random.Random(2026)
    scoreboard = PerInputScoreboard(len(dut.in_valid))
    bench = Bench(
        dut,
        pause=lambda: rng.choice([0, 0, 1, 5]),
        wish=lambda: rng.random() < 0.6,
        scoreboard=scoreboard,
    )
    await random_traffic(bench, rng)
