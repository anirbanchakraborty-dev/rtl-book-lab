"""Sends words into both inputs of the joined design and compares the counts."""

import random
from collections import deque

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly


# listing:traffic
class Input:
    """One source, which keeps its word on offer until the design takes it."""

    def __init__(self, words, rest):
        self.words = deque(words)
        self.rest = rest
        self.pause = rest()
        self.waited = 0
        self.longest = 0

    def offers(self):
        return self.pause == 0 and len(self.words) > 0

    def next_clock(self, ready):
        """Move on after a clock edge at which the design was ready or not."""
        if self.pause > 0:
            self.pause -= 1
        elif self.offers() and ready:
            self.words.popleft()
            self.pause = self.rest()
            self.waited = 0
        elif self.offers():
            self.waited += 1
            self.longest = max(self.longest, self.waited)
    # end:traffic


async def reset(dut):
    """Start the clock and hold the reset for two clocks."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.in_data.value = 0
    dut.out_ready.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0


# listing:exchange
async def exchange(dut, inputs, wish):
    """Run until each word is counted, and compare each count with the word that was taken."""
    expected = deque()
    refused = 0
    while expected or any(source.words for source in inputs):
        offers = [source.offers() for source in inputs]
        dut.in_valid.value = offers[0] | offers[1] << 1
        words = [source.words[0] if offer else 0 for source, offer in zip(inputs, offers)]
        dut.in_data.value = words[0] | words[1] << 8
        dut.out_ready.value = int(refused == 3 or wish())
        await ReadOnly()
        ready = [dut.in_ready.value[number] == 1 for number in range(2)]
        if dut.out_valid.value == 1:
            if dut.out_ready.value == 1:
                assert expected, "a count was offered before any word was taken"
                found = dut.out_data.value.to_unsigned()
                word = expected.popleft()
                assert found == word.bit_count(), f"word {word:02x} was counted as {found}"
                refused = 0
            else:
                refused += 1
        for source, offer, word, taken in zip(inputs, offers, words, ready):
            if offer and taken:
                expected.append(word)
        await FallingEdge(dut.clk)
        for source, taken in zip(inputs, ready):
            source.next_clock(taken)
    # end:exchange


# listing:tests
@cocotb.test(timeout_time=100, timeout_unit="us")
async def one_word_after_another(dut):
    """Every word value, from the two inputs in turn, with nothing waiting."""
    await reset(dut)
    for word in range(256):
        words = [[], []]
        words[word % 2] = [word]
        await exchange(dut, [Input(part, lambda: 0) for part in words], lambda: True)


@cocotb.test(timeout_time=100, timeout_unit="us")
async def two_inputs_at_random(dut):
    """Both inputs offer at random moments, and the receiver refuses a count for at most three clocks."""
    rng = random.Random(2026)
    await reset(dut)
    inputs = [Input([rng.randrange(256) for _ in range(150)], lambda: rng.randrange(20)) for _ in range(2)]
    await exchange(dut, inputs, lambda: rng.random() < 0.3)
    dut._log.info("the longest wait was %d and %d clocks", inputs[0].longest, inputs[1].longest)
    assert inputs[0].longest <= 22, f"the first input was refused for {inputs[0].longest} clocks"
# end:tests
