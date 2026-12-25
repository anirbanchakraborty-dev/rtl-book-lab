"""Directed tests made from a failure of the random traffic."""

import cocotb
from bench import Bench
from scoreboard import ArbiterModel, Scoreboard
from stream import Word


async def quick_bench(dut):
    """A bench without pauses or stalls, already started."""
    scoreboard = Scoreboard(ArbiterModel(len(dut.in_valid)))
    bench = Bench(dut, pause=lambda: 0, wish=lambda: True, scoreboard=scoreboard)
    await bench.start()
    return bench


# listing:three
@cocotb.test(timeout_time=10, timeout_unit="us")
async def after_input_two(dut):
    """Serve input 2, then let inputs 0 and 3 ask together. It is the turn of input 3."""
    bench = await quick_bench(dut)
    bench.drivers[2].todo.put_nowait(Word(2, 0x22))
    await bench.drain(1)
    for i in (0, 3):
        bench.drivers[i].todo.put_nowait(Word(i, 0x11 * i))
    await bench.drain(3)
    # end:three


# listing:every
@cocotb.test(timeout_time=10, timeout_unit="us")
async def after_every_input(dut):
    """Serve one input alone, then let all of them ask together. Repeat for each input."""
    bench = await quick_bench(dut)
    count = len(bench.drivers)
    for alone in range(count):
        bench.drivers[alone].todo.put_nowait(Word(alone, alone))
        await bench.drain(alone * (count + 1) + 1)
        for i, driver in enumerate(bench.drivers):
            driver.todo.put_nowait(Word(i, i))
        await bench.drain((alone + 1) * (count + 1))
    # end:every
