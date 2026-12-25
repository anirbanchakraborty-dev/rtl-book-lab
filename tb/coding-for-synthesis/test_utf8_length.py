import cocotb
from cocotb.triggers import Timer
from cocotb.types import LogicArray


def expected(byte):
    """The length that the form of the first byte announces, or 0 for no form."""
    if byte < 0b10000000:
        return 1
    if 0b11000000 <= byte < 0b11100000:
        return 2
    if 0b11100000 <= byte < 0b11110000:
        return 3
    if 0b11110000 <= byte < 0b11111000:
        return 4
    return 0


async def length_of(dut, value):
    dut.data.value = value
    await Timer(1, unit="ns")
    return dut.length.value


@cocotb.test()
async def all_bytes(dut):
    failures = []
    for byte in range(256):
        length = await length_of(dut, byte)
        if length != expected(byte):
            failures.append(f"{byte:08b}: length {length}, expected {expected(byte):03b}")
    assert not failures, f"{len(failures)} of 256 bytes failed:\n" + "\n".join(failures[:8])


@cocotb.test()
async def characters(dut):
    for character in "Aé€😀":
        code = character.encode("utf-8")
        assert await length_of(dut, code[0]) == len(code), f"{character!r} has {len(code)} bytes"


# listing:unknown
@cocotb.test(skip=cocotb.SIM_NAME == "Verilator")
async def unknown_byte(dut):
    length = await length_of(dut, LogicArray("XXXXXXXX"))
    assert length == 0, f"an unknown byte is reported as a character of {length} bytes"
# end:unknown
