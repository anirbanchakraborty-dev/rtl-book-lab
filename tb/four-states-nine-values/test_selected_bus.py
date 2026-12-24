import random

import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def the_addressed_value_or_zero(dut):
    rng = random.Random(2026)
    for _ in range(100):
        values = [rng.randrange(256) for _ in range(4)]
        dut.values.value = int.from_bytes(bytes(reversed(values)), "big")
        for read in (0, 1):
            for address in range(4):
                dut.read.value = read
                dut.address.value = address
                await Timer(1, unit="ns")
                expected = values[address] if read else 0
                assert dut.line.value == expected, (
                    f"read {read}, address {address}: the line is {dut.line.value}, expected {expected:08b}"
                )
