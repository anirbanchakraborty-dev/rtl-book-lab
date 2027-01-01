import cocotb
from cocotb.triggers import Combine, Timer


@cocotb.test()
async def old_way(dut):
    """The test passes, and cocotb warns that this call will go."""

    async def wait():
        await Timer(1, "ns")

    await Combine(cocotb.start_soon(wait()), cocotb.start_soon(wait()))
