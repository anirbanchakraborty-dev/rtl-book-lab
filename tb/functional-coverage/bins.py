"""Coverpoints, bins and crosses. They count what the tests reached and never judge the design."""

from collections import Counter


# listing:coverpoint
class Coverpoint:
    """One value that is worth watching, with its possible values sorted into bins."""

    def __init__(self, name, bins):
        self.name = name
        self.bins = bins
        self.hits = Counter()

    def bin_of(self, value):
        """The name of the bin that holds the value."""
        for name, values in self.bins.items():
            if value in values:
                return name
        raise ValueError(f"{self.name}: no bin holds {value}")

    def sample(self, value):
        self.hits[self.bin_of(value)] += 1

    def goals(self):
        return list(self.bins)
        # end:coverpoint


# listing:cross
class Cross(Coverpoint):
    """Every bin of one coverpoint together with every bin of another."""

    def __init__(self, first, second):
        super().__init__(f"{first.name} x {second.name}", {})
        self.first = first
        self.second = second

    def sample(self, one, other):
        self.hits[self.first.bin_of(one), self.second.bin_of(other)] += 1

    def goals(self):
        return [(a, b) for a in self.first.bins for b in self.second.bins]
        # end:cross
