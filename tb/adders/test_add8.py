"""add8 adds two eight-bit numbers and a carry, and reports signed overflow."""

import cocotb
from cocotb.triggers import Timer


# listing:model
def signed(x):
    """Read eight bits as a two's complement number."""
    return x - 256 if x >= 128 else x


def model(a, b, cin):
    """The nine-bit total, and whether the signed answer leaves the range."""
    total = a + b + cin
    overflow = not -128 <= signed(a) + signed(b) + cin <= 127
    return total, int(overflow)
# end:model


# listing:every
@cocotb.test()
async def every_input(dut):
    """Try all 131,072 combinations of a, b and cin."""
    failures = 0
    first = ""
    for a in range(256):
        dut.a.value = a
        for b in range(256):
            dut.b.value = b
            for cin in range(2):
                dut.cin.value = cin
                await Timer(1, unit="ns")
                total = 256 * int(dut.cout.value) + int(dut.sum.value)
                overflow = int(dut.overflow.value)
                if (total, overflow) != model(a, b, cin):
                    failures += 1
                    first = first or (
                        f"{a} + {b} + {cin}: total {total} overflow {overflow}, "
                        f"expected {model(a, b, cin)}"
                    )
    assert not failures, f"{failures} of 131072 inputs failed, first {first}"
# end:every
