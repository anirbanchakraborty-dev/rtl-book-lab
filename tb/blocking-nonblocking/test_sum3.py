import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


# listing:test
@cocotb.test()
async def adds_three_numbers_at_one_edge(dut):
    """The sum of the three inputs is in the register after a single edge."""
    rng = random.Random(2026)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    triples = [(1, 2, 3), (255, 255, 255)] + [tuple(rng.randrange(256) for _ in range(3)) for _ in range(200)]
    for a, b, c in triples:
        dut.a.value = a
        dut.b.value = b
        dut.c.value = c
        await FallingEdge(dut.clk)
        assert dut.sum.value.is_resolvable, f"{a} + {b} + {c}: sum is {dut.sum.value}"
        assert dut.sum.value == a + b + c, f"{a} + {b} + {c}: sum is {int(dut.sum.value)}, expected {a + b + c}"
# end:test
