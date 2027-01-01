"""A memory whose number of rows is no power of two hides a write past its end from `smtbmc`.

The solver gives such a memory a row for every address, so a word written past the end
comes back. The step `memory_map` turns the rows into registers, and the word is lost as
it is in the circuit.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MEMORY = re.compile(r"^\s*(?:reg|logic)\b[^;=(]*\]\s*\w+\s*\[(?:0:(\d+)|(\d+):0|(\d+))\]\s*;", re.MULTILINE)


def rows(text):
    """The number of rows of every memory that is written with a plain number."""
    return [int(a or b) + 1 if a or b else int(c) for a, b, c in MEMORY.findall(text)]


def odd(number):
    return number & (number - 1) != 0


def test_the_rows_are_counted():
    assert rows("  reg [7:0] mem [5:0];\n  reg [7:0] Memory[0:7];\n  logic [7:0] heights[256];") == [6, 8, 256]
    assert [n for n in (1, 2, 6, 8, 12, 256) if odd(n)] == [6, 12]


def test_an_odd_memory_is_mapped_before_smtbmc():
    wrong = []
    for script in sorted((ROOT / "formal").glob("*/*.sby")):
        text = script.read_text()
        if "smtbmc" not in text or "memory_map" in text:
            continue
        for name in re.findall(r"^\S*\.s?v$", text.partition("[files]")[2], re.MULTILINE):
            file = (script.parent / name).resolve()
            if file.is_file() and any(map(odd, rows(file.read_text()))):
                wrong.append(f"{script.relative_to(ROOT)}: {name}")
    assert not wrong
