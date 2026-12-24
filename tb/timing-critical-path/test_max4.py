"""One test for the three circuits that find the largest of four numbers."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge

LATENCY = {"max4_chain": 2, "max4_tree": 2, "max4_pipe": 3}
# The largest number in each place, then ties, then the two ends of the range.
CASES = [
    (9, 1, 2, 3), (1, 9, 2, 3), (1, 2, 9, 3), (1, 2, 3, 9),
    (7, 7, 1, 1), (1, 1, 7, 7), (0, 0, 0, 0), (255, 254, 253, 252), (127, 128, 0, 1),
]


# listing:test
@cocotb.test()
async def new_numbers_every_clock(dut):
    """Give four new numbers on every clock, and expect each answer LATENCY clocks later."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    latency = LATENCY[dut._name]
    numbers = CASES + [tuple(random.randrange(256) for _ in range(4)) for _ in range(500)]
    waiting = []
    await FallingEdge(dut.clk)
    for a, b, c, d in numbers:
        dut.a.value, dut.b.value, dut.c.value, dut.d.value = a, b, c, d
        waiting.append((a, b, c, d))
        await FallingEdge(dut.clk)
        if len(waiting) == latency:
            asked = waiting.pop(0)
            assert dut.largest.value == max(asked), (
                f"{asked}: the largest is {int(dut.largest.value)}, expected {max(asked)}"
            )
# end:test
