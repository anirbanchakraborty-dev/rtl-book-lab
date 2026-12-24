import cocotb
from cocotb.triggers import Timer


def as_signed(value, bits):
    """Read a bit pattern as a two's complement number."""
    return value - (1 << bits) if value >> (bits - 1) else value


@cocotb.test()
async def every_input(dut):
    for x in range(16):
        dut.x.value = x
        await Timer(1, unit="ns")
        assert dut.zero_ext.value.to_unsigned() == x, f"x={x:04b}: zero_ext is {dut.zero_ext.value}"
        assert dut.sign_ext.value.to_signed() == as_signed(x, 4), f"x={x:04b}: sign_ext is {dut.sign_ext.value}"
