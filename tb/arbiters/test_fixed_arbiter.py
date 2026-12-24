import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def the_lowest_request_wins(dut):
    """Every pattern of requests gives one grant, to the request with the lowest number."""
    lines = len(dut.req)
    for req in range(2**lines):
        dut.req.value = req
        await Timer(1, unit="ns")
        asking = [i for i in range(lines) if req >> i & 1]
        expected = 1 << asking[0] if asking else 0
        assert dut.grant.value == expected, f"req={req:0{lines}b} gave grant={dut.grant.value}"
