"""What each rule of psl_forms means, worked out from the recorded values of a, b and rst.

A rule starts an attempt at clock t. Each function returns the clocks at which that attempt fails."""

from itertools import count


def next_clock(a, b, rst, t):
    return [t + 1] if a[t] and not b[t + 1] else []


def three_later(a, b, rst, t):
    return [t + 3] if a[t] and not b[t + 3] else []


def twice(a, b, rst, t):
    return [k for k in (t + 1, t + 2) if not b[k]][:1] if a[t] else []


def first_b(a, b, rst, t):
    """The clock after the first b needs an a."""
    if not a[t]:
        return []
    k = next(k for k in range(t + 1, len(b)) if b[k])
    return [] if a[k + 1] else [k + 1]


def never_aab(a, b, rst, t):
    return [t + 2] if a[t] and a[t + 1] and b[t + 2] else []


# listing:meanings
def within_three(a, b, rst, t):
    return [t + 3] if a[t] and not any(b[t + 1 : t + 4]) else []


def either_gap(a, b, rst, t):
    """a b and a - b both ask for an a in the next clock, so one attempt can fail twice."""
    return [k + 1 for k in (t + 1, t + 2) if a[t] and b[k] and not a[k + 1]]


def until_too(a, b, rst, t):
    """a holds in every clock up to the first b, that clock included."""
    for k in count(t) if a[t] else ():
        if not a[k]:
            return [k]
        if b[k]:
            return []
    return []
# end:meanings


# listing:reset
def in_reset(form):
    """The same rule, given up without a report if rst is 1 before the attempt has failed."""

    def aborted(a, b, rst, t):
        return [k for k in form(a, b, rst, t) if not any(rst[t : k + 1])]

    return aborted
# end:reset


def second_clock(a, b, rst, t):
    return [t + 2] if a[t] and not b[t + 2] else []


MEANINGS = {
    "next_clock": next_clock,
    "three_later": three_later,
    "twice": twice,
    "first_b": first_b,
    "never_aab": never_aab,
    "next_reset": in_reset(second_clock),
    "within_three": within_three,
    "either_gap": either_gap,
    "until_too": until_too,
    "twice_reset": in_reset(twice),
}
MEANINGS |= {f"{name}_again": MEANINGS[name] for name in ("within_three", "either_gap", "until_too", "twice_reset")}


def failing_clocks(name, a, b, rst):
    """The clocks at which at least one attempt fails."""
    clocks = set()
    for t in range(len(a)):
        try:
            clocks.update(MEANINGS[name](a, b, rst, t))
        except (IndexError, StopIteration):  # the record ends before the attempt does
            continue
    return clocks
