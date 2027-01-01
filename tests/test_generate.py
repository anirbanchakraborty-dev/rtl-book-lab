"""What tools/generate.py takes out of the files that the generators write."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))
from generate import tidy  # noqa: E402

SOURCE = Path("fifo.py")


def test_a_source_note_keeps_the_line_and_loses_the_folder():
    text = '  (* src = "/some/folder/fifo.py:41" *) wire write;\n'
    assert tidy(text, SOURCE) == "  /* fifo.py:41 */ wire write;\n"


def test_a_note_in_the_middle_of_a_statement_does_not_cut_it():
    text = 'assign a = b (* src = "/some/folder/fifo.py:7" *) + c;\n'
    assert tidy(text, SOURCE).endswith("+ c;\n")


def test_a_note_about_another_file_goes_away():
    text = '  (* src = "/some/folder/memory.py:9" *)\n  wire read;  \n'
    assert tidy(text, SOURCE) == "  wire read;\n"
