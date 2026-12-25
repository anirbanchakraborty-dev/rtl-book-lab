"""Three words on one input. It is far too little, and it covers every line."""

import cocotb
from bench import Bench
from scoreboard import ArbiterModel, Scoreboard
from stream import Word


# listing:one
@cocotb.test(timeout_time=100, timeout_unit="us")
async def three_words(dut):
    """Input 0 sends three words, and the output takes each of them at once."""
    bench = Bench(
        dut,
        pause=lambda: 0,
        wish=lambda: True,
        scoreboard=Scoreboard(ArbiterModel(len(dut.in_valid))),
    )
    await bench.start()
    for value in (0x11, 0x22, 0x33):
        bench.drivers[0].todo.put_nowait(Word(0, value))
    await bench.drain(3)
    # end:one
