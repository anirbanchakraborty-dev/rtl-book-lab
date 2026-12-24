import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge

CLOCKS_PER_WORD = {"half_buffer": 2}


def numbers(count):
    rng = random.Random(2026)
    return [rng.randrange(256) for _ in range(count)]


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


# listing:stream
async def stream(dut, words, offer, take):
    """Send the words through and return what came out and the clocks it took."""
    sent, received, clocks = 0, [], 0
    offering, waiting = False, None
    while len(received) < len(words):
        assert clocks < 20 * len(words) + 50, f"stuck after {len(received)} words"
        offering = offering or (sent < len(words) and offer())
        dut.in_valid.value = int(offering)
        dut.in_data.value = words[sent] if offering else 0
        ready = take(dut.out_valid.value == 1)
        dut.out_ready.value = int(ready)

        await RisingEdge(dut.clk)
        clocks += 1
        valid = dut.out_valid.value == 1
        if waiting is not None:
            assert valid, "an offer was withdrawn before it was taken"
            assert dut.out_data.value == waiting, "a word changed while it waited"
        waiting = int(dut.out_data.value) if valid and not ready else None
        if valid and ready:
            received.append(int(dut.out_data.value))
        if offering and dut.in_ready.value == 1:
            sent += 1
            offering = False
        await FallingEdge(dut.clk)
    return received, clocks
# end:stream


# listing:tests
@cocotb.test()
async def a_busy_stream_keeps_its_rate(dut):
    """Both sides are willing at every clock."""
    await reset(dut)
    words = numbers(100)
    received, clocks = await stream(dut, words, lambda: True, lambda valid: True)
    assert received == words
    per_word = CLOCKS_PER_WORD.get(dut._name, 1)
    assert clocks <= per_word * len(words) + 20, f"{clocks} clocks for {len(words)} words"


@cocotb.test()
async def the_sink_stops_for_a_while(dut):
    """The sink is ready for five clocks, stops for ten and goes on."""
    await reset(dut)
    words = numbers(20)
    answers = iter([True] * 5 + [False] * 10)
    received, _ = await stream(dut, words, lambda: True, lambda valid: next(answers, True))
    assert received == words


@cocotb.test()
async def the_sink_waits_for_valid(dut):
    """The sink says ready only once it sees a word, which the rules allow."""
    await reset(dut)
    words = numbers(20)
    received, _ = await stream(dut, words, lambda: True, lambda valid: valid)
    assert received == words


@cocotb.test()
async def both_sides_stall_at_random(dut):
    """Four mixtures of a fast or slow source with a fast or slow sink."""
    await reset(dut)
    rng = random.Random(2026)
    for source in (0.3, 0.9):
        for sink in (0.3, 0.9):
            words = numbers(200)
            received, _ = await stream(
                dut, words, lambda: rng.random() < source, lambda valid: rng.random() < sink
            )
            assert received == words, f"source {source}, sink {sink}"


@cocotb.test()
async def a_reset_drops_the_waiting_words(dut):
    """Fill the design against a sink that never takes, reset it, and send fresh words."""
    await reset(dut)
    dut.in_valid.value = 1
    dut.in_data.value = 0xEE
    for _ in range(40):
        await FallingEdge(dut.clk)
    assert dut.out_valid.value == 1
    assert dut.in_ready.value == 0, "a full design still says ready"
    dut.rst.value = 1
    dut.in_valid.value = 0
    await FallingEdge(dut.clk)
    assert dut.out_valid.value == 0
    dut.rst.value = 0
    await FallingEdge(dut.clk)
    words = numbers(20)
    received, _ = await stream(dut, words, lambda: True, lambda valid: True)
    assert received == words
# end:tests
