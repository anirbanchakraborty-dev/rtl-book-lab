import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


# listing:test
@cocotb.test()
async def follows_the_order_of_its_inputs(dut):
    """Every input at random, for 2,000 edges. Reset wins over load, and load over counting."""
    rng = random.Random(2026)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    expected = 0
    for step in range(2000):
        rst = int(step < 2 or rng.random() < 0.02)
        load = int(rng.random() < 0.05)
        en, down = rng.randrange(2), rng.randrange(2)
        start = rng.choice([0, 1, 254, 255, rng.randrange(256)])
        dut.rst.value = rst
        dut.load.value = load
        dut.en.value = en
        dut.down.value = down
        dut.start.value = start
        await FallingEdge(dut.clk)
        old = expected
        if rst:
            expected = 0
        elif load:
            expected = start
        elif en:
            expected = (expected - 1 if down else expected + 1) % 256
        if step > 1:
            given = f"count {old}, rst {rst}, load {load}, start {start}, en {en}, down {down}"
            assert dut.count.value == expected, f"{given}: the next count is {int(dut.count.value)}, expected {expected}"
# end:test
