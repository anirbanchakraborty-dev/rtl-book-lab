"""A program in C on top of the driver that pssc wrote. Each load and store becomes a transfer on the bus."""

import ctypes
import subprocess
from pathlib import Path

import cocotb
from cocotb.task import bridge, resume
from loop_bench import start, transfer

HERE = Path(__file__).resolve().parent
STORE = ctypes.CFUNCTYPE(None, ctypes.c_uint32, ctypes.c_uint32)
LOAD = ctypes.CFUNCTYPE(ctypes.c_uint32, ctypes.c_uint32)


# listing:test
@cocotb.test(timeout_time=2, timeout_unit="ms")
async def eight_letters_come_back(dut):
    library = Path("firmware.so").resolve()
    subprocess.run(["cc", "-Wall", "-shared", "-fPIC", "-o", library, HERE / "firmware.c"], check=True)
    await start(dut)

    @STORE
    @resume
    async def store(address, data):
        await transfer(dut, 1, address, data)

    @LOAD
    @resume
    async def load(address):
        return await transfer(dut, 0, address, 0)

    @bridge
    def run():
        return ctypes.CDLL(str(library)).firmware(store, load)

    wrong = await run()
    assert wrong == 0, f"{wrong} of 8 letters came back wrong"
# end:test
