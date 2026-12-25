"""The stream arbiter, tested in words: drivers send them and monitors find them again."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge
from stream import InputPins, InputPort, Monitor, OutputPort, SinkDriver, SourceDriver, Word


# listing:bench
class Bench:
    """A driver and a monitor on every input, and a driver and a monitor on the output."""

    def __init__(self, dut, pause, wish):
        self.dut = dut
        pins = InputPins(dut)
        ports = [InputPort(pins, i) for i in range(len(dut.in_valid))]
        self.drivers = [SourceDriver(dut.clk, port, pause) for port in ports]
        self.inputs = [Monitor(dut.clk, port) for port in ports]
        self.sink = SinkDriver(dut.clk, dut.out_ready, wish)
        self.output = Monitor(dut.clk, OutputPort(dut))

    async def start(self):
        cocotb.start_soon(Clock(self.dut.clk, 10, unit="ns").start())
        self.dut.rst.value = 1
        self.dut.out_ready.value = 0
        await ClockCycles(self.dut.clk, 2, FallingEdge)
        self.dut.rst.value = 0
        for part in [*self.drivers, *self.inputs, self.sink, self.output]:
            cocotb.start_soon(part.run())
    # end:bench


def everything(queue):
    """All that a queue holds now, in order."""
    return [queue.get_nowait() for _ in range(queue.qsize())]


# listing:three
@cocotb.test()
async def three_words(dut):
    """Two inputs send three words, and the sink stops for two clocks in the middle."""
    wishes = iter([1, 1, 0, 0])
    bench = Bench(dut, pause=lambda: 0, wish=lambda: next(wishes, 1))
    await bench.start()
    for word in [Word(0, 0x21), Word(2, 0x47), Word(0, 0x22)]:
        bench.drivers[word.source].todo.put_nowait(word)
    await ClockCycles(dut.clk, 8, FallingEdge)
    out = everything(bench.output.found)
    for word in out:
        dut._log.info("%s", word)
    assert out == [Word(0, 0x21), Word(2, 0x47), Word(0, 0x22)]
    # end:three


# listing:random
@cocotb.test(timeout_time=100, timeout_unit="us")
async def every_word_arrives(dut):
    rng = random.Random(2026)
    bench = Bench(dut, pause=lambda: rng.choice([0, 0, 1, 5]), wish=lambda: rng.random() < 0.6)
    await bench.start()
    sent = [
        [Word(i, rng.getrandbits(len(dut.out_data))) for _ in range(60)]
        for i in range(len(bench.drivers))
    ]
    for driver, words in zip(bench.drivers, sent):
        for word in words:
            driver.todo.put_nowait(word)

    for monitor, words in zip(bench.inputs, sent):
        assert [await monitor.found.get() for _ in words] == words
    await ClockCycles(dut.clk, 20, FallingEdge)
    out = everything(bench.output.found)
    for i, words in enumerate(sent):
        arrived = [word for word in out if word.source == i]
        assert arrived == words, f"input {i} sent {len(words)} words, {len(arrived)} arrived"
    # end:random


# listing:broken
@cocotb.test(expect_fail=True)
async def a_driver_that_gives_up(dut):
    """The driver withdraws its word after one clock, and the monitor of that input notices."""
    bench = Bench(dut, pause=lambda: 0, wish=lambda: 0)
    await bench.start()
    port = bench.drivers[1].port
    for data in (0x31, 0x32):
        port.offer(Word(1, data))
        await FallingEdge(dut.clk)
    port.withdraw()
    await ClockCycles(dut.clk, 2, FallingEdge)
    # end:broken
