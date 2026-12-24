import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


async def begin(dut):
    """Start the clock and load two zeros. The load is held for two clocks."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.a_in.value, dut.b_in.value = 0, 0
    await order(dut, "load")
    await order(dut, "load")


# listing:test
async def order(dut, name):
    """Give the datapath one order for one clock."""
    for other in ("load", "swap", "subtract"):
        getattr(dut, other).value = other == name
    await FallingEdge(dut.clk)


@cocotb.test()
async def carries_out_each_order(dut):
    """The two registers and the two answers follow the orders."""
    await begin(dut)
    a, b = 0, 0
    for _ in range(2000):
        a_in = random.choice([0, 1, 255, random.randrange(256)])
        b_in = random.choice([a_in, random.randrange(256)])
        dut.a_in.value, dut.b_in.value = a_in, b_in
        name = random.choice(["load", "swap", "subtract", "none"])
        before = f"{name} with a {a} and b {b}"
        await order(dut, name)
        if name == "load":
            a, b = a_in, b_in
        elif name == "swap":
            a, b = b, a
        elif name == "subtract":
            a = (a - b) % 256
        assert dut.a.value == a, f"{before}: a is {int(dut.a.value)}"
        answers = (int(dut.a_less.value), int(dut.b_zero.value))
        assert answers == (a < b, b == 0), f"a {a} and b {b}: a_less and b_zero are {answers}"
# end:test
