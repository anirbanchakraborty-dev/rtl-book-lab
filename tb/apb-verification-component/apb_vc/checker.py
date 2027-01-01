"""The rules of the bus, checked in every cycle."""

import pyuvm
from cocotb.triggers import FallingEdge

REQUEST = ("pwrite", "paddr", "pstrb")


# listing:checker
class ApbChecker(pyuvm.uvm_component):
    async def run_phase(self):
        bus, last, waits = self.config, None, 0
        while True:
            await FallingEdge(bus.clk)
            if bus.rst.value != 0:
                last, waits = None, 0
                continue
            now = {name: bus.value(name) for name in ("psel", "penable", *REQUEST, "pwdata", "pslverr")}
            now["pready"] = bus.value("pready", missing=1)
            active = now["psel"] and now["penable"]
            ends = active and now["pready"]
            if last:  # a transfer was under way in the last cycle and did not end there
                self.rule(now["psel"], "psel falls before the end of the transfer")
                self.rule(now["penable"] or not now["psel"], "penable is low in the access phase")
                self.rule(all(now[n] == last[n] for n in REQUEST), "the request changes during the transfer")
                self.rule(not now["pwrite"] or now["pwdata"] == last["pwdata"],
                          "the written data change during the transfer")
            else:
                self.rule(not active, "penable is high in the setup phase")
            self.rule(not now["psel"] or now["pwrite"] or not now["pstrb"], "a read has strobes")
            waits = waits + 1 if active and not ends else 0
            self.rule(waits <= bus.limit, f"more than {bus.limit} wait states")
            self.rule(ends or not now["pslverr"] or not bus.quiet_error,
                      "pslverr is high outside the last cycle of a transfer")
            last = now if now["psel"] and not ends else None

    def rule(self, holds, text):
        if not holds:
            self.broken(text)

    def broken(self, text):
        raise AssertionError(f"{self.get_full_name()}: {text}")
# end:checker
