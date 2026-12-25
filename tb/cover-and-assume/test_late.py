"""A sender that keeps its word until it is taken, which is what the counter assumes."""

import random

import cocotb
from cocotb.triggers import FallingEdge
from test_ones import accepted, count_word, start


# listing:taken
@cocotb.test(timeout_time=100, timeout_unit="us")
async def a_word_is_taken(dut):
    """The counter is idle after a reset, so it has to answer one clock after the word appears."""
    await start(dut)
    dut.in_valid.value = 1
    await FallingEdge(dut.clk)
    assert dut.in_ready.value == 1, "the word is still waiting"
# end:taken


@cocotb.test(timeout_time=100, timeout_unit="us")
async def a_result_waits(dut):
    await start(dut)
    dut.in_data.value = 0x0F
    dut.in_valid.value = 1
    await accepted(dut, dut.in_ready)
    dut.in_valid.value = 0
    while dut.out_valid.value == 0:
        await FallingEdge(dut.clk)
    for _ in range(3):
        assert dut.out_valid.value == 1, "the result was withdrawn"
        assert dut.out_data.value == 4
        await FallingEdge(dut.clk)


@cocotb.test(timeout_time=100, timeout_unit="us")
async def results_are_right(dut):
    rng = random.Random(2026)
    await start(dut)
    for word in [0x00, 0xFF, 0x01, 0x80] + [rng.randrange(256) for _ in range(40)]:
        await count_word(dut, word, wait=rng.randrange(4))
