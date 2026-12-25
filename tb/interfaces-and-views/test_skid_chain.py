"""Words come out of a chain of skid buffers complete, in order, and counted."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly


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


async def until_one(dut, signal, limit=20):
    """Wait until the signal is 1, and give up after `limit` clocks."""
    await ReadOnly()
    for _ in range(limit):
        if signal.value == 1:
            return
        await FallingEdge(dut.clk)
        await ReadOnly()
    raise AssertionError(f"{signal._name} did not become 1 within {limit} clocks")


async def run(dut, words, offer, take, limit=2000):
    """Send the words. `offer()` and `take()` say whether each side is willing in this clock."""
    sent, received, clocks, held = 0, [], 0, None
    offering = False
    while len(received) < len(words):
        assert clocks < limit, f"only {len(received)} of {len(words)} words after {limit} clocks"
        # A source that has offered a word keeps offering it until it is taken.
        offering = offering or (sent < len(words) and offer())
        dut.in_valid.value = int(offering)
        dut.in_data.value = words[sent] if offering else 0
        dut.out_ready.value = int(take())
        await ReadOnly()
        given = offering and dut.in_ready.value == 1
        valid = dut.out_valid.value == 1
        word = int(dut.out_data.value) if valid else None
        assert held is None or word == held, f"the waiting word {held} became {word}"
        taken = valid and dut.out_ready.value == 1
        held = word if valid and not taken else None
        await FallingEdge(dut.clk)
        if given:
            sent += 1
            offering = False
        if taken:
            received.append(word)
            assert word == words[len(received) - 1], f"word {len(received) - 1} is {word}"
        assert dut.count.value == len(received) % 256, f"count is {int(dut.count.value)} after {len(received)} words"
        clocks += 1
    return clocks


def numbers(dut, count):
    rng = random.Random(2026)
    return [rng.randrange(2 ** len(dut.in_data)) for _ in range(count)]


@cocotb.test()
async def one_word_per_clock(dut):
    """With both sides always willing, only the length of the chain is added."""
    await reset(dut)
    words = numbers(dut, 50)
    clocks = await run(dut, words, lambda: True, lambda: True)
    assert clocks == len(words) + int(dut.STAGES.value)


@cocotb.test()
async def both_sides_pause(dut):
    """Pauses at random, for more words than the counter can count."""
    await reset(dut)
    rng = random.Random(2026)
    await run(dut, numbers(dut, 300), lambda: rng.random() < 0.6, lambda: rng.random() < 0.5)


# listing:fills
@cocotb.test()
async def a_stopped_chain_fills_up(dut):
    """A chain whose sink has stopped holds two words in each stage, and gives them back."""
    await reset(dut)
    words = numbers(dut, 40)
    room = 2 * int(dut.STAGES.value)
    for word in words[:room]:
        dut.in_valid.value = 1
        dut.in_data.value = word
        await until_one(dut, dut.in_ready)
        await FallingEdge(dut.clk)
    dut.in_valid.value = 0
    for _ in range(int(dut.STAGES.value) + 2):
        await FallingEdge(dut.clk)
    assert dut.in_ready.value == 0, "the full chain still takes a word"
    assert dut.out_valid.value == 1, "the chain waits for ready before it offers a word"
    assert dut.count.value == 0
    dut.out_ready.value = 1
    for word in words[:room]:
        await until_one(dut, dut.out_valid)
        assert int(dut.out_data.value) == word
        await FallingEdge(dut.clk)
    assert dut.count.value == room
# end:fills
