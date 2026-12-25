"""Test of the two counters for cars in a garage."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge

PLACES = 12


async def start(dut):
    """Start the clock and reset the counter."""
    dut.rst.value = 1
    dut.enter.value = 0
    dut.leave.value = 0
    Clock(dut.clk, 10, unit="ns").start()
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0


async def drive(dut, cars, enter, leave):
    """Apply one clock of traffic, check the outputs and return the new count."""
    dut.enter.value = enter
    dut.leave.value = leave
    arrives = enter and cars < PLACES
    departs = leave and cars > 0
    cars += int(arrives) - int(departs)
    await FallingEdge(dut.clk)
    assert dut.cars.value.to_unsigned() == cars, f"{dut.cars.value} for {cars} cars"
    assert dut.full.value == (cars == PLACES), f"full is {dut.full.value} with {cars} cars"
    return cars


@cocotb.test()
async def fills_and_empties(dut):
    """One car more than there is room for enters, and one more leaves."""
    await start(dut)
    cars = 0
    for _ in range(PLACES + 1):
        cars = await drive(dut, cars, 1, 0)
    for _ in range(PLACES + 1):
        cars = await drive(dut, cars, 0, 1)


@cocotb.test()
async def random_cars(dut):
    """Cars come and go at random, with busy and quiet times."""
    rng = random.Random(2026)
    await start(dut)
    cars = 0
    for _ in range(40):
        coming, going = rng.choice([(0.9, 0.3), (0.3, 0.9), (0.6, 0.6)])
        for _ in range(20):
            cars = await drive(dut, cars, int(rng.random() < coming), int(rng.random() < going))
