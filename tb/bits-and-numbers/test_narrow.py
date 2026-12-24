import cocotb
from cocotb.triggers import Timer


def as_signed(value, bits):
    """Read a bit pattern as a two's complement number."""
    return value - (1 << bits) if value >> (bits - 1) else value


@cocotb.test()
async def one_pattern_two_readings(dut):
    dut.x.value = 0b11001000
    await Timer(1, unit="ns")
    assert dut.x.value.to_unsigned() == 200
    assert dut.x.value.to_signed() == -56


@cocotb.test()
async def every_input(dut):
    for x in range(256):
        dut.x.value = x
        await Timer(1, unit="ns")
        assert int(dut.low.value) == x % 16, f"x={x:08b}: low is {dut.low.value}"
        assert dut.fits_unsigned.value == int(x <= 15), f"x={x:08b}: fits_unsigned is {dut.fits_unsigned.value}"
        fits = -8 <= as_signed(x, 8) <= 7
        assert dut.fits_signed.value == int(fits), f"x={x:08b}: fits_signed is {dut.fits_signed.value}"
