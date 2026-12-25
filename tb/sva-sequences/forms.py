"""What each rule of sequence_forms means, worked out from the recorded values of a and b.

A rule starts an attempt at clock t. Each function returns the clock at which that attempt fails, or None."""

from itertools import count


# listing:forms
def next_clock(a, b, t):
    return t + 1 if a[t] and not b[t + 1] else None


def three_later(a, b, t):
    return t + 3 if a[t] and not b[t + 3] else None


def within_three(a, b, t):
    return t + 3 if a[t] and not any(b[t + 1 : t + 4]) else None


def twice(a, b, t):
    return next((k for k in (t + 1, t + 2) if not b[k]), None) if a[t] else None


def either(a, b, t):
    return t + 2 if a[t] and not b[t + 1] and not b[t + 2] else None


def once_or_twice(a, b, t):
    if not a[t]:
        return None
    if not b[t + 1]:
        return t + 1
    return t + 3 if b[t + 2] and b[t + 3] else None
# end:forms


def rose(a, t):
    return a[t] and (t == 0 or not a[t - 1])


# listing:until
def until_b(a, b, t):
    """a holds in every clock before the first b."""
    for k in count(t) if rose(a, t) else ():
        if b[k]:
            return None
        if not a[k]:
            return k


def until_with_b(a, b, t):
    """a holds in every clock up to the first b, that clock included."""
    for k in count(t) if rose(a, t) else ():
        if not a[k]:
            return k
        if b[k]:
            return None
# end:until


throughout_b = until_with_b  # b[->1] ends at the first b, so the two rules fail at the same clocks


def range_first(a, b, t):
    """Every clock at which the first part ends needs an a in the next clock, so one attempt can fail twice."""
    return [k + 1 for k in (t + 1, t + 2) if a[t] and b[k] and not a[k + 1]]


# in the order of the bits of failed
FORMS = [
    next_clock, three_later, within_three, twice, until_b, until_with_b,
    either, once_or_twice, throughout_b, range_first,
    either, once_or_twice, throughout_b, range_first,
]  # fmt: skip
NAMES = [form.__name__ for form in FORMS[:8]] + ["throughout_b", "range_first"]
NAMES += [f"{name}_again" for name in NAMES[6:]]


def failing_clocks(form, a, b):
    """The clocks at which at least one attempt fails."""
    clocks = set()
    for t in range(len(a) - 8):
        try:
            found = form(a, b, t)
        except IndexError:  # the record ends before the attempt does
            continue
        clocks.update(found if isinstance(found, list) else [] if found is None else [found])
    return clocks
