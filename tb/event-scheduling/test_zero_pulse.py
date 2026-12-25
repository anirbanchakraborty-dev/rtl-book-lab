import cocotb
from cocotb.triggers import Timer

# How many pulses are counted for each rising edge of a.
PULSES = {"Icarus Verilog": 0, "Verilator": 0}


@cocotb.test()
async def the_language_decides_whether_the_pulse_exists(dut):
    pulses = PULSES.get(cocotb.SIM_NAME, 1)
    dut.a.value = 0
    await Timer(5, unit="ns")
    before = int(dut.seen.value)
    for change in range(1, 21):
        dut.a.value = change % 2
        await Timer(5, unit="ns")
        seen = int(dut.seen.value) - before
        dut._log.info("change %d: y is %s and %d pulses were counted", change, dut.y.value, seen)
        assert dut.y.value == 0, f"change {change}: y is {dut.y.value}"
        assert seen == change * pulses, f"change {change}: {seen} pulses, expected {change * pulses}"
