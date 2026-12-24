"""full_adder adds three bits."""

import cocotb
from cocotb.triggers import Timer


# listing:every
@cocotb.test()
async def every_row(dut):
    """Try all 8 rows of the truth table."""
    failures = []
    for row in range(8):
        a, b, cin = row >> 2, (row >> 1) & 1, row & 1
        dut.a.value = a
        dut.b.value = b
        dut.cin.value = cin
        await Timer(1, unit="ns")
        total = 2 * int(dut.cout.value) + int(dut.sum.value)
        if total != a + b + cin:
            failures.append(f"{a} + {b} + {cin}: carry {dut.cout.value} sum {dut.sum.value}")
    assert not failures, f"{len(failures)} of 8 rows failed:\n" + "\n".join(failures)
# end:every
