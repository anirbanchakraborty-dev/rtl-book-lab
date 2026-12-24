import random
from collections import deque

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge

OUTPUT_REGISTER = {"fifo_ram": 1}


def capacity(dut):
    """The words the design must hold. The port count has one bit more than an address."""
    return 2 ** (len(dut.count) - 1) + OUTPUT_REGISTER.get(dut._name, 0)


async def reset(dut):
    """Start the clock, hold the reset for two clocks, and leave one clock idle after it."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.in_data.value = 0
    dut.out_ready.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    await FallingEdge(dut.clk)


# listing:sides
class Sides:
    """Both sides of the design, and a queue that holds what the design should hold."""

    def __init__(self, dut):
        self.dut = dut
        self.rng = random.Random(2026)
        self.queue = deque()
        self.offering = self.waiting = False
        self.sent = self.received = 0

    async def run(self, clocks, offer, take):
        """Offer and take words with these probabilities, and check every clock."""
        dut = self.dut
        for _ in range(clocks):
            if not self.offering:
                self.offering = self.rng.random() < offer
                dut.in_data.value = self.rng.randrange(2 ** len(dut.in_data))
            dut.in_valid.value = int(self.offering)
            dut.out_ready.value = int(self.rng.random() < take)

            await RisingEdge(dut.clk)
            assert dut.count.value == len(self.queue), f"{len(self.queue)} words are inside"
            assert dut.out_valid.value == 1 or not self.waiting, "an offer was withdrawn"
            self.waiting = dut.out_valid.value == 1 and dut.out_ready.value == 0
            if dut.out_valid.value == 1:
                assert self.queue, "a word came out of an empty design"
                assert dut.out_data.value == self.queue[0], "not the oldest word"
                if dut.out_ready.value == 1:
                    self.queue.popleft()
                    self.received += 1
            if self.offering and dut.in_ready.value == 1:
                self.queue.append(int(dut.in_data.value))
                self.sent += 1
                self.offering = False
            await FallingEdge(dut.clk)
# end:sides


# listing:tests
@cocotb.test()
async def it_fills_and_empties(dut):
    """The sink stops until the design is full, and then the source stops."""
    await reset(dut)
    sides = Sides(dut)
    for _ in range(3):
        await sides.run(capacity(dut) + 5, offer=1, take=0)
        assert len(sides.queue) == capacity(dut), f"full with {len(sides.queue)} words"
        assert dut.in_ready.value == 0
        await sides.run(capacity(dut) + 5, offer=0, take=1)
        assert not sides.queue, f"{len(sides.queue)} words stayed inside"
        assert dut.out_valid.value == 0


@cocotb.test()
async def a_busy_design_keeps_its_rate(dut):
    """Both sides are always willing, first with an empty design and then with a full one."""
    await reset(dut)
    sides = Sides(dut)
    clocks = 3 * capacity(dut) + 20
    await sides.run(clocks, offer=1, take=1)
    assert sides.received >= clocks - 4
    await sides.run(capacity(dut) + 5, offer=1, take=0)
    before = sides.sent
    await sides.run(clocks, offer=1, take=1)
    assert sides.sent - before >= clocks - 4


@cocotb.test()
async def both_sides_stop_at_random(dut):
    """Four mixtures of a fast or slow source with a fast or slow sink."""
    await reset(dut)
    sides = Sides(dut)
    for offer in (0.9, 0.3):
        for take in (0.3, 0.9):
            await sides.run(4 * capacity(dut) + 200, offer, take)


@cocotb.test()
async def a_reset_empties_the_design(dut):
    """Nothing that waited before the reset comes out after it."""
    await reset(dut)
    await Sides(dut).run(capacity(dut) + 5, offer=1, take=0)
    dut.rst.value = 1
    dut.in_valid.value = 0
    await FallingEdge(dut.clk)
    assert dut.out_valid.value == 0
    dut.rst.value = 0
    await FallingEdge(dut.clk)
    await Sides(dut).run(3 * capacity(dut), offer=0.9, take=0.9)
# end:tests
