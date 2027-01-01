"""Words with a number in them cross a FIFO that is emptied from time to time."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer


# listing:record
class Record:
    """What was sent, and where the source asked for an empty FIFO."""

    def __init__(self):
        self.sent = 0
        self.expected = 0
        self.starts = []  # the number of the first word after each clear

    def take(self, word):
        """A word is the next one, or the first one after a clear."""
        for number in [self.expected, *self.starts]:
            if number >= self.expected and number < self.sent and number % 256 == word:
                self.expected = number + 1
                return
        raise AssertionError(f"word {word} came out, expected {self.expected % 256} or the first after a clear")
# end:record


async def source(dut, record, rng, cycles):
    for cycle in range(cycles):
        if cycle % 50 == 0:
            rate = rng.choice((0.1, 0.9))  # in a quiet stretch, the FIFO is often empty
        dut.in_valid.value = rng.random() < rate
        dut.in_data.value = record.sent % 256
        dut.clear.value = rng.random() < 0.05
        await RisingEdge(dut.in_clk)
        if dut.in_valid.value == 1 and dut.in_ready.value == 1:
            record.sent += 1
        if dut.clear.value == 1:
            record.starts.append(record.sent)
        await FallingEdge(dut.in_clk)
    dut.in_valid.value = dut.clear.value = 0


async def sink(dut, record, rng):
    while True:
        dut.out_ready.value = rng.random() < 0.6
        await RisingEdge(dut.out_clk)
        if dut.out_valid.value == 1 and dut.out_ready.value == 1:
            record.take(int(dut.out_data.value))
        await FallingEdge(dut.out_clk)


@cocotb.test()
@cocotb.parametrize(periods=[(10, 7), (7, 10), (10, 13), (13, 10), (10, 46), (46, 10)])
async def nothing_old_comes_back(dut, periods):
    in_period, out_period = periods
    Clock(dut.in_clk, in_period, "ns").start()
    Clock(dut.out_clk, out_period, "ns").start()
    dut.in_rst.value = dut.out_rst.value = 1
    dut.clear.value = dut.in_valid.value = dut.in_data.value = dut.out_ready.value = 0
    await Timer(5 * max(periods), "ns")
    await FallingEdge(dut.out_clk)
    dut.out_rst.value = 0
    await FallingEdge(dut.in_clk)
    dut.in_rst.value = 0
    record = Record()
    taking = cocotb.start_soon(sink(dut, record, random.Random(random.random())))
    await source(dut, record, random.Random(random.random()), 3000)
    await Timer(60 * max(periods), "ns")
    taking.cancel()
    assert record.expected == record.sent or record.starts[-1] == record.sent, "the last words are missing"
