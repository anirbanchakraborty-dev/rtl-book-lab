import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


async def start(dut):
    dut.we.value = 0
    dut.waddr.value = 0
    dut.wdata.value = 0
    dut.raddr_a.value = 0
    dut.raddr_b.value = 0
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)


# listing:test
@cocotb.test()
async def every_word_keeps_its_own_value(dut):
    """Fill the file, then read each pair of words with no clock edge between."""
    await start(dut)
    words = 2 ** len(dut.waddr)
    rng = random.Random(2026)
    model = [rng.randrange(2 ** len(dut.wdata)) for _ in range(words)]
    dut.we.value = 1
    for address, value in enumerate(model):
        dut.waddr.value = address
        dut.wdata.value = value
        await FallingEdge(dut.clk)
    dut.we.value = 0
    for a in range(words):
        b = (a + 3) % words
        dut.raddr_a.value = a
        dut.raddr_b.value = b
        await Timer(1, unit="ns")
        assert dut.rdata_a.value == model[a], f"port a, word {a}"
        assert dut.rdata_b.value == model[b], f"port b, word {b}"
        await FallingEdge(dut.clk)
# end:test


@cocotb.test()
async def nothing_is_written_while_we_is_0(dut):
    await start(dut)
    dut.we.value = 1
    dut.waddr.value = 5
    dut.wdata.value = 0x3C
    await FallingEdge(dut.clk)
    dut.we.value = 0
    dut.wdata.value = 0x7E
    dut.raddr_a.value = 5
    dut.raddr_b.value = 5
    await FallingEdge(dut.clk)
    assert dut.rdata_a.value == 0x3C
    assert dut.rdata_b.value == 0x3C


@cocotb.test()
async def a_new_word_shows_after_the_edge_that_writes_it(dut):
    await start(dut)
    dut.we.value = 1
    dut.waddr.value = 2
    dut.raddr_a.value = 2
    dut.wdata.value = 0x11
    await FallingEdge(dut.clk)
    dut.wdata.value = 0x22
    await Timer(1, unit="ns")
    assert dut.rdata_a.value == 0x11, "before the edge"
    await FallingEdge(dut.clk)
    assert dut.rdata_a.value == 0x22, "after the edge"
