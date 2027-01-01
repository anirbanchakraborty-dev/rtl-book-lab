"""The peripheral at the speed that it has after the reset, which no other test uses."""

import random
import sys
from pathlib import Path

import cocotb
import pyuvm

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent / name) for name in ("capstone-verification", "capstone-build")]

from test_capstone import CLOCK, CapstoneTest  # noqa: E402
from uart_agent import UartItem  # noqa: E402
from uart_env import DATA, SPEED  # noqa: E402


# listing:first
@pyuvm.test()
class FirstSpeedTest(CapstoneTest):
    """Bytes in both directions, and no write to SPEED."""

    async def body(self, dut):
        divisor, _ = await self.bus.read(SPEED)
        assert divisor == 27, f"SPEED is {divisor} after the reset, expected 27"
        bit = 16 * divisor * CLOCK
        self.env.scoreboard.window = 0.75 * bit
        for error in (-0.02, 0.02):
            self.bit = self.env.line.config.bit = bit * (1 + error)
            frames = [UartItem(random.randrange(256)) for _ in range(3)]
            line = cocotb.start_soon(self.send(*frames))
            for _ in range(3):
                await self.bus.write(DATA, random.randrange(256))
            await line
            await self.come_to_rest()
# end:first
