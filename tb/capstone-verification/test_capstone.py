"""Random traffic on both sides of the UART peripheral, two directed tests, and the plan."""

import random
import sys
import tomllib
from pathlib import Path

import cocotb
import pyuvm
from cocotb.triggers import FallingEdge, Timer

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / "capstone-build")]

from careful import CarefulScoreboard  # noqa: E402
from uart_agent import UartItem  # noqa: E402
from uart_coverage import TOTAL, UartCoverage, bins, coverpoints  # noqa: E402
from uart_env import DATA, DEPTH, SPEED, STATUS, UartScoreboard  # noqa: E402

import test_apb_uart as first_tests  # noqa: E402

CLOCK, EMPTY, LOST, BUSY = first_tests.CLOCK, first_tests.EMPTY, first_tests.LOST, first_tests.BUSY


# listing:base
class CapstoneTest(first_tests.UartTest):
    """The environment of the last chapter with another scoreboard, and coverage beside it."""

    def build_phase(self):
        pyuvm.uvm_factory().set_type_override_by_type(UartScoreboard, CarefulScoreboard)
        super().build_phase()
        self.coverage = UartCoverage("coverage", self)

    def connect_phase(self):
        self.env.bus.ap.connect(self.coverage.transfers.analysis_export)

    async def set_speed(self, divisor, error=0.0):
        """Both sides at the same speed, except that the other device is off by `error`."""
        await self.bus.write(SPEED, divisor)
        bit = 16 * max(divisor, 1) * CLOCK
        self.bit = self.env.line.config.bit = bit * (1 + error)
        self.env.scoreboard.window = 0.75 * bit

    async def come_to_rest(self):
        """Wait for the last byte to leave, read everything, and compare STATUS as a whole."""
        await self.wait_for(EMPTY | BUSY, EMPTY)
        await Timer(round(self.bit), "ns")
        while (await self.bus.read(DATA))[0]:
            pass
        expected = EMPTY | (LOST if self.env.scoreboard.lost else 0)
        for moment in ("at rest", "after a write of 0"):
            status, _ = await self.bus.read(STATUS)
            assert status == expected, f"STATUS is {status:06x} {moment}, expected {expected:06x}"
            await self.bus.write(STATUS, 0)
        self.env.scoreboard.lost = 0
        await self.bus.write(STATUS, LOST)
# end:base


# listing:habits
# How often a program does each thing: write a byte, read a byte, read STATUS, or wait for some bits.
HABITS = {
    "writes a lot": {"write": 8, "read": 1, "status": 1, "wait": 1},
    "reads a lot": {"write": 1, "read": 8, "status": 1, "wait": 4},
    "reads too late": {"write": 2, "read": 0, "status": 2, "wait": 8},
    "a bit of all": {"write": 1, "read": 1, "status": 1, "wait": 2},
}
# end:habits


# listing:random
@pyuvm.test()
class RandomTest(CapstoneTest):
    """Every round has its own speed, its own program and its own traffic on the line."""

    rounds = 16

    async def body(self, dut):
        speeds = []
        for number in range(self.rounds):
            speeds = speeds or random.sample((0, 1, 1, 2, 2, 3), 6)
            divisor = speeds.pop()
            await self.set_speed(divisor, random.choice((-0.02, 0, 0.02)) if divisor > 1 else 0)
            habit = HABITS[random.choice(list(HABITS))]
            pause = random.choice((0, 0, 4, 30))
            frames = [
                UartItem(random.randrange(256), int(random.random() < 0.8), random.uniform(0, pause))
                for _ in range(random.randint(0, 24))
            ]
            line = cocotb.start_soon(self.send(*frames))
            while not line.done():
                await self.act(random.choices(list(habit), habit.values())[0])
            await self.come_to_rest()
            self.logger.info(f"round {number}: {len(self.coverage.reached())} bins")

    async def act(self, action):
        if action == "write":
            await self.bus.write(DATA, random.randrange(256))
        elif action == "read":
            await self.bus.read(DATA)
        elif action == "status":
            await self.bus.read(STATUS)
        else:
            await Timer(random.randint(1, round(6 * self.bit)), "ns")
# end:random


# listing:meeting
@pyuvm.test()
class MeetingTest(CapstoneTest):
    """Reads DATA in every cycle around the end of a frame, with an empty, a used and a full queue."""

    async def body(self, dut):
        await self.set_speed(1)
        for level in (0, 3, DEPTH):
            for cycle in range(144, 160):
                while (await self.bus.read(STATUS))[0] >> 8 & 31 < level:
                    await self.send(UartItem(random.randrange(256)))
                await FallingEdge(dut.clk)
                line = cocotb.start_soon(self.send(UartItem(random.randrange(256))))
                await Timer(cycle * CLOCK, "ns")
                await self.bus.read(DATA)
                await line
                while (await self.bus.read(STATUS))[0] >> 8 & 31 > level:
                    await self.bus.read(DATA)
            await self.come_to_rest()
# end:meeting


# listing:levels
@pyuvm.test()
class LevelsTest(CapstoneTest):
    """Brings both queues to every pair of levels, and lets one more frame arrive at each."""

    async def body(self, dut):
        await self.set_speed(2)
        for waiting in (0, 5, DEPTH):
            for to_send in (0, 5, DEPTH):
                await self.send(*(UartItem(random.randrange(256)) for _ in range(waiting)))
                for _ in range(to_send + 2 if to_send else 0):  # one goes straight to the line
                    await self.bus.write(DATA, random.randrange(256))
                await self.bus.read(STATUS)
                await self.send(UartItem(random.randrange(256), stop=to_send % 2))
                await self.come_to_rest()
# end:levels


# listing:plan
@cocotb.test()
async def plan_test(dut):
    """Every bin belongs to an item of the plan, and was reached by a test or is waived."""
    plan = tomllib.loads((HERE / "plan.toml").read_text())
    planned = {goal for item in plan["item"] for goal in item.get("bins", [])}
    waived = {goal for waiver in plan["waiver"] for goal in waiver["bins"]}
    names = set(bins(coverpoints()))
    assert planned == names, f"not in both the plan and the coverage: {sorted(planned ^ names)}"
    missing = names - TOTAL - waived
    dut._log.info(f"{len(names & TOTAL)} of {len(names)} bins reached, {len(waived)} waived")
    assert not missing, f"never reached: {sorted(missing)}"
    assert not waived & TOTAL, f"waived, but reached: {sorted(waived & TOTAL)}"
# end:plan
