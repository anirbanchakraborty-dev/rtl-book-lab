"""The first test again, and the test that its missed mutants asked for."""

import cocotb
from cocotb.triggers import FallingEdge

from test_first import five_words_in_and_out, start  # noqa: F401

# Every bit of the data is 0 in one word and 1 in another.
WORDS = [0x00, 0xFF, 0x0F, 0xF0, 0x33, 0xCC, 0x55, 0xAA]


# listing:full
async def fill(dut):
    """Write until the FIFO is full, then offer one word too many."""
    dut.out_ready.value = 0
    dut.in_valid.value = 1
    for inside, word in enumerate(WORDS):
        assert dut.count.value == inside
        assert dut.in_ready.value == 1
        dut.in_data.value = word
        await FallingEdge(dut.clk)
    dut.in_data.value = 0x99
    await FallingEdge(dut.clk)
    dut.in_valid.value = 0
    assert dut.in_ready.value == 0
    assert dut.count.value == len(WORDS)


async def empty(dut):
    """Read every word back, and one more time than there are words."""
    dut.out_ready.value = 1
    for left in range(len(WORDS), 0, -1):
        assert dut.out_valid.value == 1
        assert dut.count.value == left
        assert dut.out_data.value == WORDS[-left]
        await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    assert dut.out_valid.value == 0
    assert dut.count.value == 0


@cocotb.test()
async def full_and_empty_twice(dut):
    """Three words go through first, so that the pointers wrap while the FIFO is full."""
    await start(dut)
    for _ in range(3):
        dut.in_valid.value = 1
        dut.out_ready.value = 1
        dut.in_data.value = 0x5A
        await FallingEdge(dut.clk)
    dut.in_valid.value = 0
    await FallingEdge(dut.clk)
    for _ in range(2):
        await fill(dut)
        await empty(dut)
    # end:full
