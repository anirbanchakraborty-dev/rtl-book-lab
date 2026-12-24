"""Tests that show what goes wrong when every bit of a word crosses on its own."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


async def start(dut):
    dut.rst.value = 1
    dut.d.value = 0b0111
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    for _ in range(3):
        await FallingEdge(dut.clk)
    dut.rst.value = 0
    for _ in range(4):
        await FallingEdge(dut.clk)
    assert dut.q.value == 0b0111


async def words(dut, count):
    seen = []
    for _ in range(count):
        await FallingEdge(dut.clk)
        seen.append(int(dut.q.value))
    return seen


# listing:tests
@cocotb.test()
async def a_word_that_changes_at_once_arrives_whole(dut):
    await start(dut)
    dut.d.value = 0b1000
    assert await words(dut, 4) == [0b0111, 0b1000, 0b1000, 0b1000]


@cocotb.test()
async def a_clock_edge_between_two_bits_makes_a_new_word(dut):
    await start(dut)
    # The rising edge comes 5 ns after the falling edge. The lower three
    # bits arrive 1 ns before it, and the upper bit 1 ns after it.
    await Timer(4, unit="ns")
    dut.d.value = 0b0000
    await Timer(2, unit="ns")
    dut.d.value = 0b1000
    assert await words(dut, 4) == [0b0111, 0b0000, 0b1000, 0b1000]
# end:tests
