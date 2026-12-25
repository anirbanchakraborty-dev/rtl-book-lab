"""Weighted random traffic, and a directed test for what the traffic never does."""

import random

import cocotb
from bench import Bench
from cocotb.triggers import FallingEdge, ReadOnly
from scoreboard import ArbiterModel, Scoreboard
from seeds import seeds
from stream import Word
from traffic import PAUSE, SinkWishes, active_inputs, next_data, pick


# listing:weighted
@cocotb.test(timeout_time=100, timeout_unit="us")
@cocotb.parametrize(seed=seeds(20))
async def weighted_words(dut, seed):
    """Random traffic that prefers the cases in which a design is likely to go wrong."""
    rng = random.Random(seed)
    sink = SinkWishes(rng)
    bench = Bench(
        dut,
        pause=lambda: pick(rng, PAUSE),
        wish=sink.wish,
        scoreboard=Scoreboard(ArbiterModel(len(dut.in_valid))),
    )
    await bench.start()
    active = active_inputs(rng, len(bench.drivers))
    for i in active:
        data = 0
        for _ in range(60):
            data = next_data(rng, len(dut.out_data), data)
            bench.drivers[i].todo.put_nowait(Word(i, data))
    await bench.drain(60 * len(active))
    dut._log.info("seed %d: inputs %s, stalls %s", seed, active, sorted(sink.stalls.items()))
    # end:weighted


# listing:directed
@cocotb.test(timeout_time=10, timeout_unit="us")
async def reset_returns_the_turn(dut):
    """A reset in the middle of the traffic gives the turn back to input 0."""
    bench = Bench(dut, pause=lambda: 0, wish=lambda: True, scoreboard=Scoreboard(ArbiterModel(len(dut.in_valid))))
    await bench.start()
    bench.drivers[1].todo.put_nowait(Word(1, 0x57))
    await bench.drain(1)
    dut.rst.value = 1
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    dut.in_valid.value = 2 ** len(dut.in_valid) - 1
    await ReadOnly()
    assert dut.in_ready.value == 1, f"after the reset in_ready is {dut.in_ready.value}"
    # end:directed
