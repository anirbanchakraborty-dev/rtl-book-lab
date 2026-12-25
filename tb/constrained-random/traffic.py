"""Random traffic for the stream arbiter, inside limits and with weights."""

from collections import Counter

# listing:weights
# Each table gives the lengths in clocks that may occur, and the weight of each.
PAUSE = {0: 12, 1: 4, 5: 3, 30: 1}
READY = {1: 4, 2: 2, 8: 2, 40: 1}
STALL = {1: 8, 2: 4, 5: 3, 20: 1}
# end:weights


# listing:pick
def pick(rng, weights):
    """One of the keys, each as often as its weight says."""
    return rng.choices(list(weights), list(weights.values()))[0]
# end:pick


# listing:active
def active_inputs(rng, count):
    """The inputs that send in this test. Any set may come up except the empty one."""
    while True:
        active = [i for i in range(count) if rng.random() < 0.5]
        if active:
            return active
# end:active


# listing:data
def next_data(rng, width, last):
    """A random word that is often the same as the last one, all zeros or all ones."""
    kind = pick(rng, {"any": 5, "same": 3, "zeros": 1, "ones": 1})
    return {"any": rng.getrandbits(width), "same": last, "zeros": 0, "ones": 2**width - 1}[kind]
# end:data


# listing:sink
class SinkWishes:
    """The wish of the sink, in runs of ready clocks and stalled clocks."""

    def __init__(self, rng):
        self.rng = rng
        self.ready = False
        self.left = 0
        self.stalls = Counter()

    def wish(self):
        if self.left == 0:
            self.ready = not self.ready
            self.left = pick(self.rng, READY if self.ready else STALL)
            if not self.ready:
                self.stalls[self.left] += 1
        self.left -= 1
        return self.ready
# end:sink
