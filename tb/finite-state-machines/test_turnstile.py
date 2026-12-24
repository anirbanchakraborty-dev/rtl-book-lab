import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


async def reset(dut):
    """Start the clock and hold the reset for two clocks, with every input at 0."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.coin.value, dut.push.value = 0, 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0


# listing:test
# The next state for each state and each pair (coin, push).
NEXT = {
    ("locked", 0, 0): "locked",
    ("locked", 0, 1): "locked",
    ("locked", 1, 0): "unlocked",
    ("locked", 1, 1): "unlocked",
    ("unlocked", 0, 0): "unlocked",
    ("unlocked", 0, 1): "locked",
    ("unlocked", 1, 0): "unlocked",
    ("unlocked", 1, 1): "locked",
}


@cocotb.test()
async def follows_the_table(dut):
    """Random coins and pushes, until every row of the table was used."""
    await reset(dut)
    assert dut.gate_open.value == 0, "the gate is open after the reset"
    rng = random.Random(2026)
    state, used = "locked", set()
    for _ in range(200):
        coin, push = rng.randrange(2), rng.randrange(2)
        dut.coin.value, dut.push.value = coin, push
        await FallingEdge(dut.clk)
        used.add((state, coin, push))
        after = NEXT[state, coin, push]
        assert dut.gate_open.value == (after == "unlocked"), (
            f"{state} with coin {coin} and push {push}: gate_open is {dut.gate_open.value}"
        )
        state = after
    assert used == set(NEXT), "some rows of the table were never used"
# end:test
