import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


@cocotb.test()
async def every_second_edge_takes_the_number_before_the_last(dut):
    numbers = random.Random(2026)
    dut.reset.value = 1
    dut.d.value = 0
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start(start_high=False))
    for _ in range(3):
        await FallingEdge(dut.clk)
    dut.reset.value = 0
    first = expected = None
    for edge in range(1, 201):
        number = numbers.randrange(256)
        dut.d.value = number
        await FallingEdge(dut.clk)
        if edge % 2 == 1:
            expected = first
        first = number
        if expected is not None:
            q = int(dut.q.value)
            assert q == expected, f"edge {edge}: q is {q}, expected {expected}"
