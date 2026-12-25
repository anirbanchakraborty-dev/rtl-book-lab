"""The tests of the second plan: random traffic, judged by the rules on every clock."""

import cocotb
from rules import Bench


# listing:random
@cocotb.test()
async def random_traffic_keeps_the_rules(dut):
    bench = Bench(dut)
    await bench.start()
    for offer, take in [(0.9, 0.9), (0.2, 0.9), (0.9, 0.2), (0.3, 0.5)]:
        for _ in range(400):
            await bench.clock(offer, take)
            if bench.rng.random() < 0.01:
                await bench.reset()
    assert not bench.coverage.missing(), f"not reached: {bench.coverage.missing()}"
# end:random
