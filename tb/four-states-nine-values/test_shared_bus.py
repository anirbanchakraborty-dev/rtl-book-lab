import random

import cocotb
from cocotb.triggers import Timer


async def ask(dut, read, address, values):
    dut.read.value = read
    dut.address.value = address
    dut.values.value = int.from_bytes(bytes(reversed(values)), "big")
    await Timer(1, unit="ns")
    return str(dut.line.value).upper()


@cocotb.test()
async def the_addressed_device_answers(dut):
    rng = random.Random(2026)
    for _ in range(100):
        values = [rng.randrange(256) for _ in range(4)]
        for address in range(4):
            line = await ask(dut, 1, address, values)
            assert line == f"{values[address]:08b}", f"address {address}: the line is {line}, expected {values[address]:08b}"


@cocotb.test()
async def nobody_drives_without_a_read(dut):
    for address in range(4):
        line = await ask(dut, 0, address, [0x3C, 0x0F, 0x55, 0xFF])
        assert line == "ZZZZZZZZ", f"address {address}: the line is {line} without a read"
