import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


async def start(dut):
    """Fill the memory, so that every later read has a known answer."""
    rng = random.Random(2026)
    model = [rng.randrange(2 ** len(dut.wdata)) for _ in range(2 ** len(dut.waddr))]
    dut.raddr.value = 0
    dut.we.value = 0
    dut.waddr.value = 0
    dut.wdata.value = 0
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    dut.we.value = 1
    for address, value in enumerate(model):
        dut.waddr.value = address
        dut.wdata.value = value
        await FallingEdge(dut.clk)
    dut.we.value = 0
    return model


@cocotb.test()
async def every_word_keeps_its_own_value(dut):
    model = await start(dut)
    for address, value in enumerate(model):
        dut.raddr.value = address
        await FallingEdge(dut.clk)
        assert dut.rdata.value == value, f"word {address}"


@cocotb.test()
async def a_read_waits_for_the_clock_edge(dut):
    model = await start(dut)
    dut.raddr.value = 1
    await FallingEdge(dut.clk)
    dut.raddr.value = 2
    await Timer(1, unit="ns")
    assert dut.rdata.value == model[1], "a new address, and no edge yet"
    await FallingEdge(dut.clk)
    assert dut.rdata.value == model[2], "after the edge"


# listing:collision
@cocotb.test()
async def a_collision_reads_the_new_word(dut):
    """Write and read one address at one edge, then read it again."""
    model = await start(dut)
    old, new = model[6], model[6] ^ 0x5A
    dut.we.value = 1
    dut.waddr.value = 6
    dut.wdata.value = new
    dut.raddr.value = 6
    await FallingEdge(dut.clk)
    assert dut.rdata.value == new, "at the edge that writes"
    dut.we.value = 0
    await FallingEdge(dut.clk)
    assert dut.rdata.value == new, "one edge later"
# end:collision


@cocotb.test()
async def reads_and_writes_at_random(dut):
    """Every edge reads, half of them write, and one edge in four meets on an address."""
    model = await start(dut)
    rng = random.Random(7)
    for _ in range(400):
        we, waddr = rng.randrange(2), rng.randrange(len(model))
        raddr = waddr if rng.randrange(4) == 0 else rng.randrange(len(model))
        wdata = rng.randrange(2 ** len(dut.wdata))
        dut.we.value, dut.waddr.value, dut.wdata.value, dut.raddr.value = we, waddr, wdata, raddr
        expected = wdata if we and waddr == raddr else model[raddr]
        if we:
            model[waddr] = wdata
        await FallingEdge(dut.clk)
        assert dut.rdata.value == expected, f"we={we} waddr={waddr} raddr={raddr}"
