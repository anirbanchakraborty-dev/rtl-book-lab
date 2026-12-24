"""Several products are on their way at the same time, and each one has to come out right."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


async def reset(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.in_a.value = 0
    dut.in_b.value = 0
    dut.in_last.value = 0
    dut.out_ready.value = 0
    for _ in range(2):
        await FallingEdge(dut.clk)
    dut.rst.value = 0


# listing:run
async def run(dut, pairs, source=lambda: True, sink=lambda: True):
    """Send all pairs and return each product with the clocks in which it moved."""
    top = 2 ** len(dut.in_a) - 1
    sent, taken, clock = [], [], 0
    offered = False
    while len(taken) < len(pairs):
        if not offered and len(sent) < len(pairs):
            offered = source()
        dut.in_valid.value = offered
        a, b, last = pairs[len(sent)] if offered else (top, top, 1)
        dut.in_a.value, dut.in_b.value, dut.in_last.value = a, b, last
        dut.out_ready.value = sink()
        await Timer(1, unit="ns")
        if offered and dut.in_ready.value == 1:
            sent.append(clock)
            offered = False
        if dut.out_valid.value == 1 and dut.out_ready.value == 1:
            result = (int(dut.out_product.value), int(dut.out_last.value))
            taken.append((*result, clock))
        await FallingEdge(dut.clk)
        clock += 1
        assert clock < 20 * len(pairs) + 100, "the products do not come out"
    return sent, taken
# end:run


def check(pairs, taken):
    for (a, b, last), (product, out_last, _) in zip(pairs, taken):
        assert product == a * b, f"{a} * {b} gave {product}"
        assert out_last == last, f"{a} * {b} came with last = {out_last}"


def some_pairs(dut, count, rng):
    top = 2 ** len(dut.in_a) - 1
    if top < 16:
        pairs = [(a, b, rng.randint(0, 1)) for a in range(top + 1) for b in range(top + 1)]
        rng.shuffle(pairs)
        return pairs
    ends = [(a, b, 0) for a in (0, 1, top) for b in (0, 1, top)]
    return ends + [
        (rng.randint(0, top), rng.randint(0, top), rng.randint(0, 1)) for _ in range(count)
    ]


# listing:tests
@cocotb.test()
async def a_product_leaves_in_every_clock(dut):
    stages = int(dut.STAGES.value)
    pairs = some_pairs(dut, 300, random.Random(2026))
    await reset(dut)
    sent, taken = await run(dut, pairs)
    check(pairs, taken)
    assert sent == list(range(len(pairs)))
    assert [clock for *_, clock in taken] == [clock + stages for clock in sent]


@cocotb.test()
async def nothing_is_lost_when_both_sides_pause(dut):
    rng = random.Random(2026)
    pairs = some_pairs(dut, 300, rng)
    await reset(dut)
    _, taken = await run(
        dut, pairs, lambda: rng.random() < 0.6, lambda: rng.random() < 0.6
    )
    check(pairs, taken)
# end:tests


@cocotb.test()
async def the_pipeline_stands_still_while_the_sink_waits(dut):
    stages = int(dut.STAGES.value)
    await reset(dut)
    dut.out_ready.value = 0
    dut.in_valid.value = 1
    dut.in_last.value = 0
    for number in range(stages):
        assert dut.in_ready.value == 1
        dut.in_a.value, dut.in_b.value = number % 4 + 1, 3
        await FallingEdge(dut.clk)
    dut.in_a.value, dut.in_b.value = 0, 0
    for _ in range(10):
        await Timer(1, unit="ns")
        assert dut.in_ready.value == 0
        assert dut.out_valid.value == 1
        assert dut.out_product.value == 3
        await FallingEdge(dut.clk)
    dut.in_valid.value = 0
    dut.out_ready.value = 1
    for number in range(stages):
        await Timer(1, unit="ns")
        assert dut.out_valid.value == 1
        assert dut.out_product.value == 3 * (number % 4 + 1)
        await FallingEdge(dut.clk)
    assert dut.out_valid.value == 0


@cocotb.test()
async def a_reset_empties_every_stage(dut):
    stages = int(dut.STAGES.value)
    await reset(dut)
    dut.out_ready.value = 1
    dut.in_valid.value = 1
    for _ in range(stages):
        await FallingEdge(dut.clk)
    dut.in_valid.value = 0
    dut.rst.value = 1
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    for _ in range(stages + 2):
        assert dut.out_valid.value == 0
        await FallingEdge(dut.clk)
