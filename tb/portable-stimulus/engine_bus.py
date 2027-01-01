"""The bus that pssc's engine sees. Each access goes through a pipe to the cocotb test, which holds the real bus."""

import os

from zuspec.be.bc.platform.base import Platform


# listing:platform
class Bus(Platform):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.asks = os.fdopen(int(os.environ["PSS_ASKS"]), "w")
        self.answers = os.fdopen(int(os.environ["PSS_ANSWERS"]))

    def _ask(self, line):
        print(line, file=self.asks, flush=True)
        return int(self.answers.readline(), 16)

    def _write(self, width, addr, data):
        self._ask(f"write {addr:x} {data:x}")

    def _read(self, width, addr):
        return self._ask(f"read {addr:x} 0")
# end:platform
