import cocotb
from cocotb.triggers import Timer
from fixed_point import ONE, rounded


@cocotb.test()
async def ties_go_to_the_even_neighbour(dut):
    """The library differs from round_saturate at every second tie, and nowhere else."""
    ties = different = 0
    for value in range(-ONE * 5 // 4, ONE * 5 // 4 + 1):
        dut.value.value = value
        await Timer(1, unit="ns")
        y = dut.y.value.to_signed()
        expected = rounded(value)
        if value % 128 == 64:
            ties += 1
            if expected % 2 != 0 and -(ONE + 64) <= value < ONE - 64:
                expected -= 1
                different += 1
        assert y == expected, f"value={value}: y is {y}, expected {expected}"
    dut._log.info("%d ties, %d rounded the other way", ties, different)
    assert different == 128
