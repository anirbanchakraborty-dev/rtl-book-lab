"""Verilator 5.054 accepts the weights of a dist behind `randomize() with` and ignores them."""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def block(text, start):
    """The brace block that opens at or after `start`."""
    first = text.index("{", start)
    depth = 0
    for index in range(first, len(text)):
        depth += {"{": 1, "}": -1}.get(text[index], 0)
        if depth == 0:
            return text[first : index + 1]
    return text[first:]


def ignored_weights(text):
    """The lines of `text` on which such a call starts."""
    calls = re.finditer(r"randomize\s*\([^)]*\)\s*with\s*\{", text)
    return [text.count("\n", 0, c.start()) + 1 for c in calls if re.search(r"\bdist\b", block(text, c.start()))]


def test_the_form_is_recognized():
    assert ignored_weights("a;\nx.randomize() with {\n  y dist {0 := 3, 1 := 1};\n}") == [2]
    assert ignored_weights("constraint c {y dist {0 := 3};}\nx.randomize() with {y == 0;}") == []


def test_no_file_of_the_book_uses_it():
    files = [f for folder in ("hdl", "tb") for f in sorted((ROOT / folder).rglob("*.sv"))]
    found = [f"{f.relative_to(ROOT)}:{n}" for f in files for n in ignored_weights(f.read_text())]
    assert found == []
