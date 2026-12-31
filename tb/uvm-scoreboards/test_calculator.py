"""Ask the calculator in any order and look up each answer by its label."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


async def reset(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.out_ready.value = 0
    dut.in_label.value = 0
    dut.in_times.value = 0
    dut.in_a.value = 0
    dut.in_b.value = 0
    for _ in range(2):
        await FallingEdge(dut.clk)
    dut.rst.value = 0


def ask(dut, label, times, a, b):
    dut.in_valid.value = 1
    dut.in_label.value = label
    dut.in_times.value = times
    dut.in_a.value = a
    dut.in_b.value = b


@cocotb.test()
async def a_sum_overtakes_a_product(dut):
    await reset(dut)
    dut.out_ready.value = 1
    ask(dut, 1, 1, 200, 201)
    await Timer(1, unit="ns")
    assert dut.in_ready.value == 1
    assert dut.out_valid.value == 0
    await FallingEdge(dut.clk)
    ask(dut, 2, 0, 200, 201)
    await Timer(1, unit="ns")
    assert dut.in_ready.value == 1, "a sum has to wait for a product"
    assert dut.out_valid.value == 1
    assert (int(dut.out_label.value), int(dut.out_value.value)) == (2, 401)
    await FallingEdge(dut.clk)
    dut.in_valid.value = 0
    clocks = 1
    await Timer(1, unit="ns")
    while dut.out_valid.value == 0:
        await FallingEdge(dut.clk)
        await Timer(1, unit="ns")
        clocks += 1
        assert clocks < 50, "no product"
    assert (int(dut.out_label.value), int(dut.out_value.value)) == (1, 40200)
    assert clocks == 8


@cocotb.test()
async def a_waiting_sum_stays(dut):
    await reset(dut)
    ask(dut, 1, 1, 9, 9)
    await FallingEdge(dut.clk)
    ask(dut, 2, 0, 5, 6)
    for _ in range(15):  # long enough for the product to be ready
        await Timer(1, unit="ns")
        assert dut.out_valid.value == 1
        assert (int(dut.out_label.value), int(dut.out_value.value)) == (2, 11)
        assert dut.in_ready.value == 0
        await FallingEdge(dut.clk)
    dut.out_ready.value = 1
    await FallingEdge(dut.clk)
    dut.in_valid.value = 0
    await Timer(1, unit="ns")
    assert (int(dut.out_label.value), int(dut.out_value.value)) == (1, 81)


@cocotb.test()
async def any_order(dut):
    await reset(dut)
    due = {}
    asked = answered = overtaken = 0
    question = None
    for _ in range(20000):
        if question is None and asked < 1000 and random.random() < 0.7:
            question = (asked % 16, int(random.random() < 0.3), random.randrange(256), random.randrange(256))
            ask(dut, *question)
        if question is None:
            dut.in_valid.value = 0
        dut.out_ready.value = int(random.random() < 0.5)
        await Timer(1, unit="ns")
        if question and dut.in_ready.value == 1:
            label, times, a, b = question
            assert label not in due, "the label is still in use"
            due[label] = a * b if times else a + b
            asked += 1
            question = None
        if dut.out_valid.value == 1 and dut.out_ready.value == 1:
            label, value = int(dut.out_label.value), int(dut.out_value.value)
            assert label in due, f"nobody asked for an answer with label {label}"
            overtaken += next(iter(due)) != label
            assert due.pop(label) == value
            answered += 1
        if answered == 1000:
            break
        await FallingEdge(dut.clk)
    assert answered == 1000
    assert overtaken > 100
