"""A 2-bit counter with a synchronous reset and an enable, in Amaranth."""

import sys

from amaranth import Module
from amaranth.back import verilog
from amaranth.lib import wiring
from amaranth.lib.wiring import In, Out


class Counter(wiring.Component):
    en: In(1)
    count: Out(2)

    def elaborate(self, platform):
        m = Module()
        # The sync domain supplies the clk and rst ports.
        with m.If(self.en):
            m.d.sync += self.count.eq(self.count + 1)
        return m


if __name__ == "__main__":
    with open(sys.argv[1], "w") as out:
        out.write(verilog.convert(Counter(), name="counter"))
