import itertools
import random

import cocotb
from cocotb.triggers import Timer


# listing:test
@cocotb.test()
async def adds(dut):
    """The smallest and largest numbers in every combination, then 200 pairs at random."""
    width = len(dut.a)
    top = 2**width - 1
    rng = random.Random(2026)
    cases = list(itertools.product((0, 1, top), (0, 1, top), (0, 1)))
    cases += [(rng.randint(0, top), rng.randint(0, top), rng.randrange(2)) for _ in range(200)]
    for a, b, cin in cases:
        dut.a.value = a
        dut.b.value = b
        dut.cin.value = cin
        await Timer(1, unit="ns")
        got = (int(dut.cout.value) << width) + int(dut.sum.value)
        assert got == a + b + cin, f"{width} bits: {a} + {b} + {cin} gave {got}"
# end:test
