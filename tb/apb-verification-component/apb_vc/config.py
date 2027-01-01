"""Everything about one bus that differs between designs."""

from dataclasses import dataclass

REQUEST = ("psel", "penable", "pwrite", "paddr", "pwdata", "pstrb")


# listing:config
@dataclass
class ApbConfig:
    top: object                # the design, from cocotb
    prefix: str = ""           # "a_" finds a_psel, a_penable and so on
    clock: str = "clk"
    reset: str = "rst"
    active: bool = True        # False: watch the bus and drive nothing
    limit: int = 16            # the largest number of wait states
    quiet_error: bool = True   # pslverr must be low outside the last cycle

    def __post_init__(self):
        self.clk, self.rst = getattr(self.top, self.clock), getattr(self.top, self.reset)

    def signal(self, name):
        """The signal of this bus, or None if the design has no such signal."""
        return getattr(self.top, self.prefix + name, None)

    def value(self, name, missing=0):
        signal = self.signal(name)
        return missing if signal is None else int(signal.value)

    def drive(self, name, value):
        signal = self.signal(name)
        if signal is not None:
            signal.value = value

    def idle(self):
        """No transfer, and every signal of the requester at a known value."""
        for name in REQUEST:
            self.drive(name, 0)
# end:config

    @property
    def all_strobes(self):
        """One strobe for every byte of the data."""
        return 2 ** (len(self.signal("pwdata")) // 8) - 1
