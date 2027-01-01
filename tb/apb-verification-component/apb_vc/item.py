"""One transfer."""

import pyuvm


class ApbItem(pyuvm.uvm_sequence_item):
    """`strobe` None means every byte. The driver fills in `error`, and `data` of a read."""

    def __init__(self, write, address, data=0, strobe=None, gap=0):
        super().__init__("transfer")
        self.write, self.address, self.data = write, address, data
        self.strobe, self.gap = strobe, gap
        self.error, self.waits = None, None

    def __str__(self):
        kind = "write" if self.write else "read"
        end = ", error" if self.error else ""
        return f"{kind} {self.address:x}, data {self.data:x}{end}"
