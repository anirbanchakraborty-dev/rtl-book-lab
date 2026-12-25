"""The skid buffer, tested with the drivers and the monitor of the arbiter."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge
from stream import Monitor, SinkDriver, SourceDriver, Word, now


# listing:port
class PlainPort:
    """One stream with a valid, a ready and a data signal, such as in_valid, in_ready, in_data."""

    def __init__(self, dut, name):
        self.name = name
        self.valid_pin = getattr(dut, f"{name}_valid")
        self.ready_pin = getattr(dut, f"{name}_ready")
        self.data_pin = getattr(dut, f"{name}_data")

    def offer(self, word):
        self.valid_pin.value = 1
        self.data_pin.value = word.data

    def withdraw(self):
        self.valid_pin.value = 0

    def valid(self):
        return self.valid_pin.value == 1

    def ready(self):
        return self.ready_pin.value == 1

    def word(self):
        return Word(0, self.data_pin.value.to_unsigned(), now())
    # end:port


# listing:skid
@cocotb.test(timeout_time=100, timeout_unit="us")
async def every_word_arrives(dut):
    rng = random.Random(2026)
    source, output = PlainPort(dut, "in"), PlainPort(dut, "out")
    driver = SourceDriver(dut.clk, source, pause=lambda: rng.choice([0, 0, 1, 5]))
    sink = SinkDriver(dut.clk, dut.out_ready, wish=lambda: rng.random() < 0.6)
    monitors = [Monitor(dut.clk, source), Monitor(dut.clk, output)]

    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    source.withdraw()
    dut.rst.value = 1
    await ClockCycles(dut.clk, 2, FallingEdge)
    dut.rst.value = 0
    for part in [driver, sink, *monitors]:
        cocotb.start_soon(part.run())

    words = [Word(0, rng.getrandbits(len(dut.in_data))) for _ in range(200)]
    for word in words:
        driver.todo.put_nowait(word)
    for monitor in monitors:
        assert [await monitor.found.get() for _ in words] == words
    # end:skid
