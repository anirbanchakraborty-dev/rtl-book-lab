"""The same random traffic, judged by a model that was copied from a faulty design."""

import cocotb
from rules import Bench


# listing:copied
class CopiedTurns:
    """Who may send next, as the design does it: a number that counts the words."""

    def __init__(self, lines):
        self.lines = lines
        self.turn = 0

    def winner(self, offers):
        order = [(self.turn + i) % self.lines for i in range(self.lines)]
        return next((i for i in order if i in offers), None)

    def served(self, i):
        self.turn = (self.turn + 1) % self.lines
# end:copied


@cocotb.test()
async def random_traffic_agrees_with_the_copy(dut):
    bench = Bench(dut, turns=CopiedTurns)
    await bench.start()
    for offer, take in [(0.9, 0.9), (0.2, 0.9), (0.9, 0.2), (0.3, 0.5)]:
        for _ in range(400):
            await bench.clock(offer, take)
