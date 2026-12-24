import random

import cocotb
from cocotb.triggers import Timer


# listing:test
@cocotb.test()
async def adds_the_chosen_number(dut):
    """For each set of numbers, ask for one sum and then the other."""
    rng = random.Random(2026)
    for _ in range(200):
        a, b, c = (rng.randrange(256) for _ in range(3))
        dut.a.value = a
        dut.b.value = b
        dut.c.value = c
        for use_b in (0, 1):
            dut.use_b.value = use_b
            await Timer(1, unit="ns")
            expected = ((b if use_b else a) + c) % 256
            assert dut.y.value == expected, f"a={a} b={b} c={c} use_b={use_b}: y is {int(dut.y.value)}"
# listing:end
