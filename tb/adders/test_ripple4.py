"""ripple4 adds two four-bit numbers and a carry."""

import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def every_input(dut):
    """Try all 512 combinations of a, b and cin."""
    failures = []
    for a in range(16):
        for b in range(16):
            for cin in range(2):
                dut.a.value = a
                dut.b.value = b
                dut.cin.value = cin
                await Timer(1, unit="ns")
                total = 16 * int(dut.cout.value) + int(dut.sum.value)
                if total != a + b + cin:
                    failures.append(f"{a} + {b} + {cin}: got {total}, expected {a + b + cin}")
    assert not failures, f"{len(failures)} of 512 inputs failed:\n" + "\n".join(failures[:5])
