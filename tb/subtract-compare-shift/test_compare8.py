"""compare8 compares two eight-bit numbers, read as unsigned or as signed."""

import cocotb
from cocotb.triggers import Timer


# listing:model
def signed(x):
    """Read eight bits as a two's complement number."""
    return x - 256 if x >= 128 else x


def model(a, b, is_signed):
    """Whether a equals b, and whether a is less than b."""
    if is_signed:
        a, b = signed(a), signed(b)
    return int(a == b), int(a < b)
# end:model


# listing:every
@cocotb.test()
async def every_input(dut):
    """Try all 65,536 pairs in both modes."""
    failures = 0
    first = ""
    for a in range(256):
        dut.a.value = a
        for b in range(256):
            dut.b.value = b
            for is_signed in range(2):
                dut.is_signed.value = is_signed
                await Timer(1, unit="ns")
                got = int(dut.equal.value), int(dut.less.value)
                if got != model(a, b, is_signed):
                    failures += 1
                    first = first or (
                        f"a {a:08b} b {b:08b} signed {is_signed}: "
                        f"equal, less {got}, expected {model(a, b, is_signed)}"
                    )
    assert not failures, f"{failures} of 131072 inputs failed, first {first}"
# end:every
