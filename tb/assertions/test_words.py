"""Words go in and come out in the same order. The test sees the ports for words and nothing else."""

import random
from collections import deque

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge
from cocotb.utils import get_sim_time


# listing:words
async def words(dut, rng, speeds, clocks=200):
    """Offer and take words at each pair of speeds in turn, and compare what comes out."""
    sent = deque()
    offering = False
    for offer, take in speeds:
        for _ in range(clocks):
            if not offering:
                offering = rng.random() < offer
                dut.in_data.value = rng.randrange(256)
            dut.in_valid.value = int(offering)
            dut.out_ready.value = int(rng.random() < take)

            await RisingEdge(dut.clk)
            if dut.out_valid.value == 1 and dut.out_ready.value == 1:
                now = f"at {get_sim_time('ns'):.0f} ns"
                assert sent, f"{now} a word came out, and none was inside"
                due, found = sent.popleft(), int(dut.out_data.value)
                assert found == due, f"{now} the word {found:02x} came out, and {due:02x} was due"
            if offering and dut.in_ready.value == 1:
                sent.append(int(dut.in_data.value))
                offering = False
            await FallingEdge(dut.clk)
# end:words


@cocotb.test(timeout_time=100, timeout_unit="us")
async def words_keep_their_order(dut):
    """A receiver that is a little slower than the sender, and then one that is faster."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.in_data.value = 0
    dut.out_ready.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0

    await words(dut, random.Random(2026), speeds=[(0.7, 0.5), (0.5, 0.7)])
