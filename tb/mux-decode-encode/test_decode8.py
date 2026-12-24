"""decode8 raises the one output line that its input names."""

import cocotb
from cocotb.triggers import Timer


# listing:every
@cocotb.test()
async def every_input(dut):
    """Line a is 1 for each a, and no other line is."""
    for a in range(8):
        dut.a.value = a
        await Timer(1, unit="ns")
        y = dut.y.value
        assert y == 1 << a, f"a={a:03b}: y is {y}, expected {1 << a:08b}"
        assert y.to_unsigned().bit_count() == 1, f"a={a:03b}: y is {y}, not exactly one line"
# end:every
