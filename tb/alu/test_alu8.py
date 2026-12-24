"""Both ALUs compute the same ten operations and four flags."""

import random

import cocotb
from cocotb.triggers import Timer

# listing:model
NAMES = ["add", "sub", "and", "or", "xor", "sll", "srl", "sra", "slt", "sltu"]


def signed(x):
    """Read eight bits as a two's complement number."""
    return x - 256 if x >= 128 else x


def model(op, a, b):
    """Return result, zero, negative, carry and overflow for one operation."""
    name = NAMES[op] if op < len(NAMES) else "unused"
    distance = b % 8
    answers = {
        "add": a + b,
        "sub": a - b,
        "and": a & b,
        "or": a | b,
        "xor": a ^ b,
        "sll": a << distance,
        "srl": a >> distance,
        "sra": signed(a) >> distance,
        "slt": signed(a) < signed(b),
        "sltu": a < b,
        "unused": 0,
    }
    result = int(answers[name]) % 256
    carry = overflow = 0
    if name == "add":
        carry = int(a + b > 255)
        overflow = int(not -128 <= signed(a) + signed(b) <= 127)
    if name == "sub":
        carry = int(a >= b)
        overflow = int(not -128 <= signed(a) - signed(b) <= 127)
    return result, int(result == 0), int(result >= 128), carry, overflow
# end:model


# listing:check
async def check(dut, op, a, b):
    """Apply one input and return "" or a description of the wrong answer."""
    dut.op.value = op
    dut.a.value = a
    dut.b.value = b
    await Timer(1, unit="ns")
    got = tuple(
        int(port.value)
        for port in (dut.result, dut.zero, dut.negative, dut.carry, dut.overflow)
    )
    if got == model(op, a, b):
        return ""
    name = NAMES[op] if op < len(NAMES) else f"code {op}"
    return f"{name} {a}, {b}: got {got}, expected {model(op, a, b)}"
# end:check


# listing:random
@cocotb.test()
async def random_inputs(dut):
    """Try 2,000 random inputs and stop at the first wrong answer."""
    source = random.Random(1)
    for count in range(1, 2001):
        op, a, b = source.randrange(16), source.randrange(256), source.randrange(256)
        wrong = await check(dut, op, a, b)
        assert not wrong, f"random check {count}, {wrong}"
# end:random


# listing:every
@cocotb.test()
async def every_input(dut):
    """Try all 1,048,576 combinations of operation, a and b."""
    failures = 0
    first = ""
    for case in range(2**20):
        op, a, b = case >> 16, (case >> 8) & 255, case & 255
        wrong = await check(dut, op, a, b)
        if wrong:
            failures += 1
            first = first or f"at check {case + 1}, {wrong}"
    assert failures == 0, f"{failures} of {2**20} inputs failed, first {first}"
# end:every
