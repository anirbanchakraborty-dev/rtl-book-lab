import cocotb
from cocotb.triggers import Timer


# listing:test
@cocotb.test()
async def every_choice(dut):
    """One output for each of 0, 1 and 2, and none for 3."""
    for sel, expected in enumerate(["001", "010", "100", "000"]):
        dut.sel.value = sel
        await Timer(1, unit="ns")
        assert str(dut.y.value) == expected, f"sel={sel}: y is {dut.y.value}, expected {expected}"
# listing:end
