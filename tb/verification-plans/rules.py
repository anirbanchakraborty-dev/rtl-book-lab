"""The checks of the second plan, written from the rules and not from the design."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly
from coverage_record import Coverage


# listing:turns
class Turns:
    """Who may send next, by the rule: the search starts after the input served last."""

    def __init__(self, lines):
        self.circle = list(range(lines))

    def winner(self, offers):
        return next((i for i in self.circle if i in offers), None)

    def served(self, i):
        at = self.circle.index(i) + 1
        self.circle = self.circle[at:] + self.circle[:at]
# end:turns


class Bench:
    """Random sources, a random sink, and one check for each row of the plan."""

    def __init__(self, dut, turns=Turns):
        self.dut = dut
        self.lines = len(dut.in_valid)
        self.width = len(dut.out_data)
        self.rng = random.Random(2026)
        self.make_turns = turns
        self.coverage = Coverage(dut)
        self.clear()

    def clear(self):
        """What a reset leaves behind: no offers, an empty output and the first turn for input 0."""
        self.offers = {}
        self.inside = None
        self.turns = self.make_turns(self.lines)

    async def start(self):
        cocotb.start_soon(Clock(self.dut.clk, 10, unit="ns").start())
        self.dut.out_ready.value = 0
        await self.reset()
        await self.reset()

    async def reset(self):
        """One clock with the reset active. The offers of the sources are withdrawn."""
        self.clear()
        self.drive()
        self.dut.rst.value = 1
        await ReadOnly()
        if self.dut.out_valid.value.is_resolvable:
            self.coverage.sample()
        await FallingEdge(self.dut.clk)
        self.dut.rst.value = 0

    def drive(self):
        self.dut.in_valid.value = sum(1 << i for i in self.offers)
        self.dut.in_data.value = sum(word << i * self.width for i, word in self.offers.items())

    async def clock(self, offer, take):
        """One clock in which each silent source and the sink decide at random."""
        for i in range(self.lines):
            if i not in self.offers and self.rng.random() < offer:
                self.offers[i] = self.rng.randrange(2**self.width)
        self.drive()
        self.dut.out_ready.value = int(self.rng.random() < take)
        await ReadOnly()
        self.coverage.sample()
        self.check()
        await FallingEdge(self.dut.clk)

    # listing:check
    def check(self):
        """Compare one clock with the rules, just before its edge."""
        dut = self.dut
        found = None
        if dut.out_valid.value == 1:
            found = int(dut.out_source.value), int(dut.out_data.value)
        assert found == self.inside, f"words: {found} at the output, {self.inside} expected"

        taken = found is not None and dut.out_ready.value == 1
        moved = [i for i in self.offers if dut.in_ready.value[i] == 1]
        if found is not None and not taken:
            assert not moved, f"stall: input {moved} sends while the output is full"
            return
        self.inside = None
        winner = self.turns.winner(self.offers)
        if winner is not None:
            assert moved == [winner], f"turns: input {moved} sends, but it is the turn of {winner}"
            self.inside = winner, self.offers.pop(winner)
            self.turns.served(winner)
    # end:check
