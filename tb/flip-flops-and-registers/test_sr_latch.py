import random

import cocotb
from cocotb.triggers import Timer


# listing:model
class SrLatchModel:
    """Reference model: the two outputs once both gates have settled."""

    def __init__(self) -> None:
        self.stored = 0

    def inputs(self, s: int, r: int) -> tuple[int, int]:
        if s and r:
            return 0, 0
        if s:
            self.stored = 1
        elif r:
            self.stored = 0
        return self.stored, 1 - self.stored
# end:model


async def apply(dut, model: SrLatchModel, s: int, r: int) -> None:
    dut.s.value = s
    dut.r.value = r
    await Timer(1, unit="ns")
    actual = (int(dut.q.value), int(dut.q_n.value))
    expected = model.inputs(s, r)
    assert actual == expected, f"s={s} r={r}: (q, q_n) is {actual}, expected {expected}"


# listing:table
@cocotb.test()
async def follows_the_truth_table(dut):
    """Set and hold, reset and hold, then both inputs at 1."""
    model = SrLatchModel()
    for s, r in [(1, 0), (0, 0), (0, 1), (0, 0), (1, 1), (0, 1)]:
        await apply(dut, model, s, r)
# end:table


# listing:random
@cocotb.test()
async def holds_after_random_inputs(dut):
    """1,000 random steps that never go from 11 straight to 00."""
    rng = random.Random(2026)
    model = SrLatchModel()
    s, r = 0, 1
    await apply(dut, model, s, r)
    for _ in range(1000):
        choices = [(0, 0), (0, 1), (1, 0), (1, 1)]
        if (s, r) == (1, 1):
            choices.remove((0, 0))
        s, r = rng.choice(choices)
        await apply(dut, model, s, r)
# end:random
