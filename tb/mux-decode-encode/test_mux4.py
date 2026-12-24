"""mux4 passes the input that sel names, checked on all 64 inputs."""

import cocotb
from cocotb.triggers import Timer


# listing:model
def chosen(d, sel):
    """The reference model: bit number sel of d."""
    return (d >> sel) & 1
# end:model


# listing:every
@cocotb.test()
async def every_input(dut):
    """Try all 16 values of d with each of the four selections."""
    failures = []
    for sel in range(4):
        for d in range(16):
            dut.sel.value = sel
            dut.d.value = d
            await Timer(1, unit="ns")
            got = dut.y.value
            if got != chosen(d, sel):
                failures.append(f"sel={sel:02b} d={d:04b}: y is {got}, expected {chosen(d, sel)}")
    assert not failures, f"{len(failures)} of 64 inputs failed:\n" + "\n".join(failures)
# end:every
