"""A reference model of the stream arbiter, and two scoreboards that use what it predicts."""

from collections import deque

from rules import Turns


# listing:model
class ArbiterModel:
    """Predicts what the output has to deliver, from what the inputs offer."""

    def __init__(self, inputs):
        self.turns = Turns(inputs)

    def accept(self, word, offers):
        """An input hands over a word while the inputs in offers have one."""
        winner = self.turns.winner(offers)
        assert word.source == winner, f"{word} was accepted in the turn of input {winner}"
        self.turns.served(winner)
        return word
    # end:model


# listing:scoreboard
class Scoreboard:
    """Compares every word at the output with the word that is due."""

    def __init__(self, model, limit=None):
        self.model = model
        self.limit = limit
        self.due = deque()
        self.accepted = 0
        self.compared = 0

    def accept(self, word, offers):
        self.due.append(self.model.accept(word, offers))
        self.accepted += 1

    def arrive(self, word):
        assert self.due, f"{word} arrived, and nothing is due"
        self.compare(word, self.due.popleft())

    def compare(self, word, wanted):
        assert word == wanted, f"{word} arrived, and {wanted} is due"
        age = word.time - wanted.time
        assert self.limit is None or age <= self.limit, f"{word} arrived after {age} ns"
        self.compared += 1

    def left(self):
        """The words that are still due."""
        return list(self.due)
    # end:scoreboard

    # listing:finish
    def finish(self):
        """The checks at the end of a test."""
        left = self.left()
        assert not left, f"{len(left)} still due, the first is {left[0]}"
        assert self.compared > 0, "no word was compared"
    # end:finish


# listing:perinput
class PerInputScoreboard(Scoreboard):
    """Knows the order of the words of each input, and leaves the order of the inputs open."""

    def __init__(self, inputs):
        super().__init__(model=None)
        self.due = [deque() for _ in range(inputs)]

    def accept(self, word, offers):
        self.due[word.source].append(word)
        self.accepted += 1

    def arrive(self, word):
        line = self.due[word.source]
        assert line, f"{word} arrived, and nothing of input {word.source} is due"
        self.compare(word, line.popleft())

    def left(self):
        return [word for line in self.due for word in line]
    # end:perinput
