import cocotb
from cocotb.triggers import Timer


# listing:model
def count_ones(x):
    """The reference model: Python's own count of the 1 bits in x."""
    return x.bit_count()
# end:model


# listing:every
@cocotb.test()
async def every_input(dut):
    """Try all 256 inputs and name every one that gives a wrong count."""
    failures = []
    for x in range(256):
        dut.x.value = x
        await Timer(1, unit="ns")
        got = dut.count.value
        if got != count_ones(x):
            failures.append(f"x={x:08b}: count is {got}, expected {count_ones(x)}")
    assert not failures, f"{len(failures)} of 256 inputs failed:\n" + "\n".join(failures)
# end:every
