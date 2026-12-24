import random
from collections import deque

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge


async def reset(dut, start=True):
    """Hold the reset for two clocks, and leave one clock idle after it."""
    if start:
        cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.in_data.value = 0
    dut.out_ready.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    await FallingEdge(dut.clk)


# listing:inputs
class Inputs:
    """One source for each input, and a queue of the words that are still inside."""

    def __init__(self, dut):
        self.dut = dut
        self.lines = len(dut.in_valid)
        self.width = len(dut.out_data)
        self.rng = random.Random(2026)
        self.offers = [None] * self.lines
        self.inside = [deque() for _ in range(self.lines)]
        self.served = [0] * self.lines
        self.held = None

    def drive(self, offer):
        """A source without an offer makes a new one with the probability of its line."""
        for i in range(self.lines):
            if self.offers[i] is None and self.rng.random() < offer[i]:
                self.offers[i] = self.rng.randrange(2**self.width)
        valid = sum(1 << i for i, word in enumerate(self.offers) if word is not None)
        data = sum((word or 0) << i * self.width for i, word in enumerate(self.offers))
        self.dut.in_valid.value = valid
        self.dut.in_data.value = data
# end:inputs

    # listing:check
    def check(self):
        """At a clock edge: note the words that enter, and compare the one that leaves."""
        dut = self.dut
        ready = int(dut.in_ready.value)
        for i in range(self.lines):
            if self.offers[i] is not None and ready >> i & 1:
                self.inside[i].append(self.offers[i])
                self.offers[i] = None

        offer = None
        if dut.out_valid.value == 1:
            offer = (int(dut.out_source.value), int(dut.out_data.value))
        assert self.held is None or offer == self.held, "a waiting offer was changed"
        self.held = offer
        if offer is not None and dut.out_ready.value == 1:
            source, word = offer
            assert self.inside[source], f"a word of source {source} that was never sent"
            assert word == self.inside[source].popleft()
            self.served[source] += 1
            self.held = None
    # end:check

    async def run(self, clocks, offer, take):
        for _ in range(clocks):
            self.drive(offer)
            self.dut.out_ready.value = int(self.rng.random() < take)
            await RisingEdge(self.dut.clk)
            self.check()
            await FallingEdge(self.dut.clk)


# listing:tests
@cocotb.test()
async def busy_inputs_share_the_output(dut):
    """Four inputs that never pause get the same share, and no clock is lost."""
    await reset(dut)
    inputs = Inputs(dut)
    await inputs.run(4, offer=[1] * inputs.lines, take=1)
    inputs.served = [0] * inputs.lines
    await inputs.run(25 * inputs.lines, offer=[1] * inputs.lines, take=1)
    assert inputs.served == [25] * inputs.lines


@cocotb.test()
async def one_input_alone_gets_everything(dut):
    """The clocks of the inputs that have nothing to send are not wasted."""
    for line in range(len(dut.in_valid)):
        await reset(dut, start=line == 0)
        inputs = Inputs(dut)
        only = [int(i == line) for i in range(inputs.lines)]
        await inputs.run(4, offer=only, take=1)
        before = inputs.served[line]
        await inputs.run(20, offer=only, take=1)
        assert inputs.served[line] == before + 20


@cocotb.test()
async def offers_wait_for_a_slow_sink(dut):
    """With random sources and a sink that stops, no word is lost, repeated or changed."""
    await reset(dut)
    inputs = Inputs(dut)
    for take in (0.2, 0.9, 0.5):
        await inputs.run(500, offer=[0.9, 0.3, 0.1, 0.6], take=take)
    await inputs.run(10 * inputs.lines, offer=[0] * inputs.lines, take=1)
    assert not any(inputs.inside), "words are left in the design"
    assert min(inputs.served) > 0
# end:tests
