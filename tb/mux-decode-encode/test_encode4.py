"""encode4 reports the highest active line, and whether there is one."""

import cocotb
from cocotb.triggers import Timer


# listing:every
@cocotb.test()
async def every_input(dut):
    """Try all 16 patterns of active lines."""
    failures = []
    for req in range(16):
        dut.req.value = req
        await Timer(1, unit="ns")
        valid = int(req != 0)
        code = req.bit_length() - 1 if req else 0
        if dut.valid.value != valid or dut.code.value != code:
            failures.append(
                f"req={req:04b}: valid {dut.valid.value} code {dut.code.value}, "
                f"expected {valid} and {code:02b}"
            )
    assert not failures, f"{len(failures)} of 16 inputs failed:\n" + "\n".join(failures)
# end:every
