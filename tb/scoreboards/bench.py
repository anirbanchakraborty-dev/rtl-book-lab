"""The testbench of the stream arbiter, with a scoreboard behind its monitors."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge
from stream import InputPins, InputPort, Monitor, OutputPort, SinkDriver, SourceDriver, Word


# listing:bench
class Bench:
    """The drivers and monitors of every port, and a scoreboard that hears all monitors."""

    def __init__(self, dut, pause, wish, scoreboard):
        self.dut = dut
        pins = InputPins(dut)
        ports = [InputPort(pins, i) for i in range(len(dut.in_valid))]
        self.drivers = [SourceDriver(dut.clk, port, pause) for port in ports]
        self.inputs = [Monitor(dut.clk, port) for port in ports]
        self.sink = SinkDriver(dut.clk, dut.out_ready, wish)
        self.output = Monitor(dut.clk, OutputPort(dut))
        self.scoreboard = scoreboard

    async def start(self):
        cocotb.start_soon(Clock(self.dut.clk, 10, unit="ns").start())
        self.dut.rst.value = 1
        self.dut.out_ready.value = 0
        await ClockCycles(self.dut.clk, 2, FallingEdge)
        self.dut.rst.value = 0
        for part in [*self.drivers, *self.inputs, self.sink, self.output]:
            cocotb.start_soon(part.run())
        for monitor in self.inputs:
            cocotb.start_soon(self.hear_input(monitor))
        cocotb.start_soon(self.hear_output())
    # end:bench

    # listing:hear
    def offers(self):
        """The numbers of the inputs that offer a word now."""
        valid = self.dut.in_valid.value
        return {i for i in range(len(self.inputs)) if valid[i] == 1}

    async def hear_input(self, monitor):
        while True:
            word = await monitor.found.get()
            self.scoreboard.accept(word, self.offers())

    async def hear_output(self):
        while True:
            word = await self.output.found.get()
            self.scoreboard.arrive(word)
    # end:hear

    # listing:drain
    async def drain(self, words):
        """Wait until all words are accepted, give the last ones time to leave, and finish."""
        while self.scoreboard.accepted < words:
            await FallingEdge(self.dut.clk)
        await ClockCycles(self.dut.clk, 40, FallingEdge)
        self.scoreboard.finish()
    # end:drain


# listing:traffic
async def random_traffic(bench, rng, count=60):
    """Every input sends count random words. Returns when all of them are checked."""
    await bench.start()
    for i, driver in enumerate(bench.drivers):
        for _ in range(count):
            driver.todo.put_nowait(Word(i, rng.getrandbits(len(bench.dut.out_data))))
    await bench.drain(count * len(bench.drivers))
    # end:traffic
