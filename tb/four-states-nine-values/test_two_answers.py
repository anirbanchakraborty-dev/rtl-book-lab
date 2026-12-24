import cocotb
from cocotb.triggers import Timer
from cocotb.types import LogicArray

FIRST, SECOND = 0x0F, 0x3C

# What the line shows for each value of drive. Verilator knows only 0 and 1.
SEEN = {
    "Icarus Verilog": {"00": "ZZZZZZZZ", "01": "00001111", "11": "00XX11XX", "1X": "XXXXXXXX"},
    "Verilator": {"00": "00000000", "01": "00001111", "11": "00111111"},
    "VHDL": {"00": "ZZZZZZZZ", "01": "00001111", "11": "00XX11XX", "1X": "00111100"},
}


@cocotb.test()
async def the_line_shows_what_this_simulator_makes_of_it(dut):
    dut.first.value = FIRST
    dut.second.value = SECOND
    for drive, expected in SEEN.get(cocotb.SIM_NAME, SEEN["VHDL"]).items():
        dut.drive.value = LogicArray(drive)
        await Timer(1, unit="ns")
        line = str(dut.line.value).upper()
        dut._log.info("drive %s: the line shows %s", drive, line)
        assert line == expected, f"drive {drive}: the line shows {line}, expected {expected}"
