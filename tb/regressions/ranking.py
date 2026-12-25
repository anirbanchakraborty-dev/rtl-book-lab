"""Choose the few tests that reach everything the many reach."""

from collections import namedtuple

Report = namedtuple("Report", ["seed", "clocks", "reached"])


# listing:rank
def rank(reports):
    """Seeds in the order of what each adds, until no seed adds anything."""
    missing = set().union(*(report.reached for report in reports))
    chosen = []
    while missing:
        best = max(reports, key=lambda report: (len(report.reached & missing), -report.clocks))
        chosen.append(best.seed)
        missing -= best.reached
    return chosen
# end:rank
