"""The PSL forms of the lab psl-for-vhdl: which of them each simulator reports as their meaning says."""

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tb" / "psl-for-vhdl"))

import compare_forms  # noqa: E402

# NVC 1.23.1 accepts these four and gets their failures wrong. GHDL 6.1.0 gets every form right.
WRONG = {
    "nvc": {"within_three", "either_gap", "until_too", "twice_reset"},
    "ghdl": set(),
}


@pytest.mark.parametrize("simulator", ["nvc", "ghdl"])
def test_only_the_known_forms_are_wrong(simulator, tmp_path):
    counts = compare_forms.compare(simulator, tmp_path)
    assert {name for name, count in counts.items() if count.missed or count.false} == WRONG[simulator]


@pytest.mark.parametrize("simulator", ["nvc", "ghdl"])
def test_every_form_was_put_to_the_test(simulator, tmp_path):
    assert min(count.due for count in compare_forms.compare(simulator, tmp_path).values()) >= 20
