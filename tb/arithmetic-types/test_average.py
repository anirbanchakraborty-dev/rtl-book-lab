import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def every_pair_of_numbers(dut):
    for a in range(-128, 128):
        dut.a.value = a
        for b in range(-128, 128):
            dut.b.value = b
            await Timer(1, unit="ns")
            y = dut.y.value.to_signed()
            assert y == (a + b) // 2, f"a={a} b={b}: y is {y}, expected {(a + b) // 2}"
