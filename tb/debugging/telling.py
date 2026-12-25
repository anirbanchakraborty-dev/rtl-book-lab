"""A scoreboard whose message says what happened before the failure."""

from collections import deque

from scoreboard import Scoreboard


# listing:telling
class TellingScoreboard(Scoreboard):
    """Adds the last accepted words, and who offered one, to the message of a failure."""

    def __init__(self, model, keep=4):
        super().__init__(model)
        self.recent = deque(maxlen=keep)

    def accept(self, word, offers):
        self.recent.append(f"{word}, offers from {sorted(offers)}")
        try:
            super().accept(word, offers)
        except AssertionError as error:
            first = str(error).splitlines()[0]
            raise AssertionError("\n  ".join([first, *self.recent])) from error
    # end:telling
