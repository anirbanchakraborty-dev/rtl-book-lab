"""The FIFO in Amaranth, and a program that writes it as Verilog for the sizes it is given. The pointer never returns to zero by itself."""

import sys
from pathlib import Path

from amaranth.back import verilog
from amaranth.hdl import Module, Signal
from amaranth.lib import wiring
from amaranth.lib.memory import Memory
from amaranth.lib.wiring import In, Out


# listing:fifo
class Fifo(wiring.Component):
    def __init__(self, depth, width):
        self.depth, self.width = depth, width
        super().__init__({
            "in_valid": In(1),
            "in_ready": Out(1),
            "in_data": In(width),
            "out_valid": Out(1),
            "out_ready": In(1),
            "out_data": Out(width),
            "count": Out(range(depth + 1)),
        })

    def next(self, ptr):
        return ptr + 1

    def elaborate(self, platform):
        m = Module()
        m.submodules.mem = mem = Memory(shape=self.width, depth=self.depth, init=[])
        entry = mem.write_port()
        exit = mem.read_port(domain="comb")
        wr_ptr = Signal(range(self.depth))
        rd_ptr = Signal(range(self.depth))
        write = self.in_valid & self.in_ready
        read = self.out_valid & self.out_ready

        m.d.comb += [
            self.in_ready.eq(self.count != self.depth),
            self.out_valid.eq(self.count != 0),
            entry.addr.eq(wr_ptr),
            entry.data.eq(self.in_data),
            entry.en.eq(write),
            exit.addr.eq(rd_ptr),
            self.out_data.eq(exit.data),
        ]
        m.d.sync += self.count.eq(self.count + write - read)
        with m.If(write):
            m.d.sync += wr_ptr.eq(self.next(wr_ptr))
        with m.If(read):
            m.d.sync += rd_ptr.eq(self.next(rd_ptr))
        return m
# end:fifo


# listing:main
if __name__ == "__main__":
    for size in sys.argv[1:]:
        depth, width = map(int, size.split("x"))
        name = f"amaranth_fifo_{size}"
        Path(f"{name}.v").write_text(verilog.convert(Fifo(depth, width), name=name))
# end:main
