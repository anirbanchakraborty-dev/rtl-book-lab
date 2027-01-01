"""The lock does its work, and its answers say nothing about the code except right or wrong."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


async def start(dut, code):
    """Start the clock and reset the lock, which then guards this code."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.start.value = 0
    dut.guess.value = 0
    dut.code.value = code
    for _ in range(2):
        await FallingEdge(dut.clk)
    dut.rst.value = 0
    await FallingEdge(dut.clk)


# listing:ask
async def ask(dut, guess):
    """Try one guess, and return the answer and the number of clock cycles it took."""
    dut.guess.value = guess
    dut.start.value = 1
    await FallingEdge(dut.clk)
    dut.start.value = 0
    dut.guess.value = 0
    cycles = 1
    while dut.done.value != 1:
        assert dut.opened.value == 0
        await FallingEdge(dut.clk)
        cycles += 1
        assert cycles < 20, "no answer"
    return dut.opened.value == 1, cycles
    # end:ask


# listing:works
@cocotb.test()
async def only_the_code_opens_it(dut):
    code = random.getrandbits(16)
    await start(dut, code)
    assert (await ask(dut, code))[0]
    for bit in range(16):
        assert not (await ask(dut, code ^ (1 << bit)))[0]
    for _ in range(200):
        guess = random.getrandbits(16)
        assert (await ask(dut, guess))[0] == (guess == code)
# end:works


# listing:thief
@cocotb.test()
async def a_stopwatch_does_not_help(dut):
    """A thief tries every value of a digit and keeps the one whose answer takes longest."""
    code = random.getrandbits(16)
    await start(dut, code)
    known, tries = 0, 0
    for digit in range(4):
        times = {}
        for value in range(16):
            guess = known | value << (4 * digit)
            opened, cycles = await ask(dut, guess)
            tries += 1
            assert not opened, f"the thief opened the lock with {guess:04x} after {tries} tries"
            times[value] = cycles
        known |= max(times, key=times.get) << (4 * digit)
# end:thief
