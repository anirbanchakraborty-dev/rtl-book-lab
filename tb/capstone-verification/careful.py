"""The scoreboard of the UART for traffic in which reads and arrivals come close together."""

from cocotb.utils import get_sim_time
from uart_env import DATA, DEPTH, UartScoreboard


# listing:careful
class CarefulScoreboard(UartScoreboard):
    """A read close to an arrival may come before it or after it, and both are right.

    `window` is the time in which the order is open. A frame whose fate is open is marked
    as doubtful. The next reads show whether the design has kept it.
    """

    window = 0

    def build_phase(self):
        super().build_phase()
        self.early = []  # bytes that were read before the monitor reported them
        self.last_lost = None
        self.last_read = -1e9

    def arrival(self, frame):
        now = frame.time = get_sim_time("ns")
        frame.doubtful = False
        if self.early:
            data, when = self.early.pop(0)
            assert now - when < self.window, f"DATA gave {data:03x} long before a frame arrived"
            self.compare(data, frame)
            return
        certain = sum(not waiting.doubtful for waiting in self.received)
        just_read = now - self.last_read < self.window
        if certain == DEPTH:
            self.lost += 1
            self.last_lost = frame
        else:
            frame.doubtful = len(self.received) + just_read >= DEPTH
            self.received.append(frame)

    def read_data(self, data):
        now = get_sim_time("ns")
        if data and self.last_lost and now - self.last_lost.time < self.window:
            self.last_lost.doubtful = True  # the read may have made room just in time
            self.received.append(self.last_lost)
            self.lost -= 1
        self.last_lost = None
        while self.received and self.received[0].doubtful and self.skipped(data):
            self.received.pop(0)
            self.lost += 1
        if data:
            self.last_read = now
            if self.received:
                self.compare(data, self.received.pop(0))
            else:
                self.early.append((data, now))
        elif self.received:
            age = now - self.received[0].time
            assert age < self.window, f"DATA gives nothing, but {self.received[0]} is waiting"

    def skipped(self, data):
        """Whether an answer shows that the doubtful frame in front was lost."""
        return data != self.answer(self.received[0])
# end:careful

    def answer(self, frame):
        return 1 << 9 | (not frame.stop) << 8 | frame.data

    def compare(self, data, frame):
        expected = self.answer(frame)
        assert data == expected, f"DATA gives {data:03x}, expected {expected:03x}"
        self.read += 1

    # listing:transfer
    def transfer(self, item):
        if item.address == DATA and not item.write:
            assert not item.error, "a read of DATA was refused"
            self.read_data(item.data)
        elif item.address == DATA and item.strobe & 1:
            waiting = len(self.to_send)  # the byte on the line is one of them
            if item.error:
                assert waiting >= DEPTH, f"a byte was refused with {waiting} others waiting"
            else:
                assert waiting <= DEPTH, f"a byte was accepted with {waiting} others waiting"
                self.to_send.append(item.data & 0xFF)
    # end:transfer

    def check_phase(self):
        super().check_phase()
        assert not self.early, f"DATA gave {len(self.early)} bytes that never arrived"
