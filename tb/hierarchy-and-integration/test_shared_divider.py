import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, with_timeout


# listing:model
class Requests:
    """The requests that the design has taken, and the answers that it owes."""

    def __init__(self, dut):
        self.dut = dut
        self.width = int(dut.WIDTH.value)
        self.sources = 2 ** int(dut.SOURCE_BITS.value)
        self.owed = []
        self.answers = 0

    def part(self, signal, source):
        return int(signal.value) >> (source * self.width) & (2**self.width - 1)

    async def watch_requests(self):
        while True:
            await RisingEdge(self.dut.clk)
            taken = int(self.dut.in_valid.value) & int(self.dut.in_ready.value)
            for source in range(self.sources):
                if taken >> source & 1:
                    a = self.part(self.dut.in_a, source)
                    b = self.part(self.dut.in_b, source)
                    answer = divmod(a, b) if b else (2**self.width - 1, a)
                    self.owed.append((source, *answer))

    async def watch_answers(self):
        while True:
            await RisingEdge(self.dut.clk)
            if self.dut.out_valid.value and self.dut.out_ready.value:
                source = int(self.dut.out_source.value)
                quotient = int(self.dut.out_quotient.value)
                remainder = int(self.dut.out_remainder.value)
                assert (source, quotient, remainder) == self.owed.pop(0)
                self.answers += 1
# end:model


async def start(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.in_a.value = 0
    dut.in_b.value = 0
    dut.out_ready.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    requests = Requests(dut)
    cocotb.start_soon(requests.watch_requests())
    cocotb.start_soon(requests.watch_answers())
    return requests


def drive(dut, requests, offers):
    """Put the offers, a dictionary from a source to its two numbers, on the inputs."""
    valid = a = b = 0
    for source, (dividend, divisor) in offers.items():
        valid |= 1 << source
        a |= dividend << (source * requests.width)
        b |= divisor << (source * requests.width)
    dut.in_valid.value = valid
    dut.in_a.value = a
    dut.in_b.value = b


async def send(dut, requests, number, rng, busy):
    """Every source sends its own requests, and offers one with the chance `busy`."""
    most = 2**requests.width - 1
    left = {source: number for source in range(requests.sources)}
    offers = {}
    while any(left.values()) or offers:
        for source in left:
            if source not in offers and left[source] and rng.random() < busy:
                offers[source] = (rng.randint(0, most), rng.randint(0, most))
                left[source] -= 1
        drive(dut, requests, offers)
        await RisingEdge(dut.clk)
        taken = int(dut.in_valid.value) & int(dut.in_ready.value)
        for source in range(requests.sources):
            if taken >> source & 1:
                del offers[source]
        await FallingEdge(dut.clk)
    drive(dut, requests, offers)


async def take(dut, requests, number, rng, busy):
    while requests.answers < number:
        dut.out_ready.value = int(rng.random() < busy)
        await FallingEdge(dut.clk)


# listing:tests
@cocotb.test()
async def one_request_at_a_time(dut):
    requests = await start(dut)
    dut.out_ready.value = 1
    for source in (0, 1, 1, 0):
        drive(dut, requests, {source: (13, 4)})
        await FallingEdge(dut.clk)
        drive(dut, requests, {})
        for _ in range(2 * requests.width + 8):
            await FallingEdge(dut.clk)
    assert requests.answers == 4


@cocotb.test()
async def every_source_gets_its_own_answers(dut):
    for busy, ready in ((1.0, 1.0), (0.1, 1.0), (1.0, 0.1), (0.5, 0.5)):
        requests = await start(dut) if busy == ready == 1.0 else requests
        rng = random.Random(2026)
        total = requests.answers + 30 * requests.sources
        cocotb.start_soon(send(dut, requests, 30, rng, busy))
        await with_timeout(take(dut, requests, total, random.Random(1), ready), 200, "us")
        assert not requests.owed


@cocotb.test()
async def a_slow_reader_stops_the_sources(dut):
    requests = await start(dut)
    places = 2 ** int(dut.ADDR_BITS.value)
    cocotb.start_soon(send(dut, requests, 10, random.Random(3), 1.0))
    for _ in range((places + 3) * (requests.width + 4)):
        await FallingEdge(dut.clk)
    # The queue is full, one answer waits in the divider and one request in the arbiter.
    assert len(requests.owed) == places + 2
    total = 10 * requests.sources
    await with_timeout(take(dut, requests, total, random.Random(4), 1.0), 100, "us")
# end:tests
