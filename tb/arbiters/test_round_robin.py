import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


async def reset(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.req.value = 0
    dut.accept.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0


# listing:model
class Turns:
    """The rule in Python: start after the last winner and take the first that asks."""

    def __init__(self, lines):
        self.lines = lines
        self.last = lines - 1

    def winner(self, req):
        for step in range(1, self.lines + 1):
            i = (self.last + step) % self.lines
            if req >> i & 1:
                return i
        return None


async def compare(dut, model, req, accept):
    """Apply one clock of inputs, check the grant, and return the line that was served."""
    dut.req.value = req
    dut.accept.value = accept
    await Timer(1, unit="ns")
    winner = model.winner(req)
    expected = 0 if winner is None else 1 << winner
    assert dut.grant.value == expected, f"req={req:b} after {model.last} gave {dut.grant.value}"
    await FallingEdge(dut.clk)
    if accept and winner is not None:
        model.last = winner
        return winner
    return None
# end:model


# listing:tests
@cocotb.test()
async def everybody_gets_a_turn(dut):
    """When all lines ask all the time, they are served one after the other."""
    await reset(dut)
    model = Turns(len(dut.req))
    everybody = 2**model.lines - 1
    served = [await compare(dut, model, everybody, 1) for _ in range(3 * model.lines)]
    assert served == list(range(model.lines)) * 3


@cocotb.test()
async def the_turn_waits_for_accept(dut):
    """A grant that is not accepted uses up no turn."""
    await reset(dut)
    model = Turns(len(dut.req))
    everybody = 2**model.lines - 1
    for accept in (1, 0, 0, 0, 1, 0, 1):
        await compare(dut, model, everybody, accept)
    assert model.last == 2


@cocotb.test()
async def random_requests_follow_the_rule(dut):
    """The grant agrees with the model for any mixture of requests."""
    await reset(dut)
    model = Turns(len(dut.req))
    rng = random.Random(2026)
    for _ in range(2000):
        await compare(dut, model, rng.randrange(2**model.lines), rng.randrange(2))
# end:tests
