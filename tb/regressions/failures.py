"""Group the failed tests below a folder by what their messages say."""

import re
import sys
from collections import defaultdict
from pathlib import Path
from xml.etree import ElementTree


# listing:signature
def signature(message):
    """The message with # for each number, so that failures of one kind read alike."""
    return re.sub(r"\b(\d[0-9a-f]*|[0-9a-f]{2})\b", "#", message)
# end:signature


# listing:group
def group(folder):
    """The number of tests, and for each signature its failures as pairs of test and message."""
    tests, groups = 0, defaultdict(list)
    for results in sorted(folder.rglob("results.xml")):
        for case in ElementTree.parse(results).iter("testcase"):
            tests += 1
            for failure in [*case.iter("failure"), *case.iter("error")]:
                message = failure.get("message").splitlines()[0]
                groups[signature(message)].append((case.get("name"), message))
    return tests, groups
# end:group


def main(folder):
    tests, groups = group(folder)
    if not tests:
        sys.exit(f"no results.xml with tests below {folder}")
    if not groups:
        print(f"no failures in {tests} test{'s' if tests > 1 else ''}")
    for text, failures in sorted(groups.items(), key=lambda item: -len(item[1])):
        name, message = failures[0]
        print(f"{len(failures)} failure{'s' if len(failures) > 1 else ''}: {text}")
        print(f"  first: {name}")
        print(f"  {message}")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
