import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def all_bytes(dut):
    failures = []
    for byte in range(256):
        bits = f"{byte:08b}"
        expected = len(bits) - len(bits.lstrip("1"))
        dut.data.value = byte
        await Timer(1, unit="ns")
        if dut.ones.value != expected:
            failures.append(f"{bits}: ones {dut.ones.value}, expected {expected:04b}")
    assert not failures, f"{len(failures)} of 256 bytes failed:\n" + "\n".join(failures[:8])
