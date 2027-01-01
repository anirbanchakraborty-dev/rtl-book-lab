"""cocotb refuses to wait for a time of 0, so a wait that is drawn or rounded needs a guard."""

import re
from pathlib import Path

TB = Path(__file__).resolve().parent.parent / "tb"
CALL = re.compile(r"\bTimer\((.*)")


def risky(line):
    """A draw that can give 0, or a rounded product of two variables, with nothing in the line that prevents a 0."""
    found = CALL.search(line)
    if not found or " or " in found[1]:
        return False
    zero = r"randrange\((?!\s*[1-9]\d*\s*,)|randint\(\s*0\s*,|round\([a-z_.]+ \* [a-z_.]+\)|uniform\(\s*0\s*,"
    return bool(re.search(zero, found[1]))


def test_the_check_knows_the_forms():
    assert risky('await Timer(random.randrange(15 * BIT), "ns")')
    assert risky('await Timer(round(gap * bit), "ns")')
    assert risky('await Timer(random.randint(0, 9), "ns")')
    assert not risky('await Timer(random.randrange(1, 9), "ns")')
    assert not risky('await Timer(random.randrange(15 * BIT) or 1, "ns")')
    assert not risky('await Timer(round(bit * 1.5), "ns")')
    assert not risky('await Timer(5, "ns")')


def test_no_wait_can_be_zero():
    found = [
        f"{path.relative_to(TB)}:{number}: {line.strip()}"
        for path in sorted(TB.rglob("*.py"))
        for number, line in enumerate(path.read_text().splitlines(), 1)
        if risky(line)
    ]
    assert not found, "\n".join(found)
