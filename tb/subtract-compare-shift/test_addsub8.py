"""addsub8 adds or subtracts two eight-bit numbers, and reports carry and overflow."""

import cocotb
from cocotb.triggers import Timer


# listing:model
def signed(x):
    """Read eight bits as a two's complement number."""
    return x - 256 if x >= 128 else x


def model(a, b, subtract):
    """The eight-bit result, the carry, and signed overflow."""
    if subtract:
        exact = signed(a) - signed(b)
        carry = a >= b
    else:
        exact = signed(a) + signed(b)
        carry = a + b > 255
    return exact % 256, int(carry), int(not -128 <= exact <= 127)
# end:model


# listing:every
@cocotb.test()
async def every_input(dut):
    """Try all 65,536 pairs, adding and subtracting."""
    failures = 0
    first = ""
    for a in range(256):
        dut.a.value = a
        for b in range(256):
            dut.b.value = b
            for subtract in range(2):
                dut.subtract.value = subtract
                await Timer(1, unit="ns")
                got = (
                    int(dut.result.value),
                    int(dut.carry.value),
                    int(dut.overflow.value),
                )
                if got != model(a, b, subtract):
                    failures += 1
                    sign = "-" if subtract else "+"
                    first = first or (
                        f"{a} {sign} {b}: result, carry, overflow {got}, "
                        f"expected {model(a, b, subtract)}"
                    )
    assert not failures, f"{failures} of 131072 inputs failed, first {first}"
# end:every
