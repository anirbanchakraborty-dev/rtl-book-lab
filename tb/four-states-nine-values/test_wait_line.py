import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def one_device_is_enough_to_wait(dut):
    for hold in range(8):
        dut.hold.value = hold
        await Timer(1, unit="ns")
        line = str(dut.line.value)
        if hold:
            assert line == "0", f"hold {hold:03b}: the line is {line}"
        else:
            assert line in ("1", "H"), f"nobody holds the line, and it is {line}"
        assert str(dut.waiting.value) == str(int(hold != 0)), f"hold {hold:03b}: waiting is {dut.waiting.value}"
