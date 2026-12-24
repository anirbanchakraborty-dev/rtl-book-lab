"""The waveform drawer turns a recording into a picture of what was recorded."""

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

VCD = """$timescale 1ns $end
$scope module top $end
$var wire 1 c clk $end
$var wire 4 n count [3:0] $end
$upscope $end
$enddefinitions $end
#0
0c
bxxxx n
#5
1c
b0111 n
#10
0c
"""


def draw(tmp_path, *more):
    recording = tmp_path / "small.vcd"
    recording.write_text(VCD)
    command = [sys.executable, ROOT / "tools" / "waves.py", recording, "--title", "Two signals", *more]
    return subprocess.run(command, capture_output=True, text=True)


def test_a_bus_shows_its_numbers_and_an_unknown_value_shows_x(tmp_path):
    result = draw(tmp_path, "--signals", "clk,count", "--until", "10")
    assert result.returncode == 0, result.stderr
    assert "<title>Two signals</title>" in result.stdout
    assert ">x</text>" in result.stdout
    assert ">7</text>" in result.stdout


def test_a_signal_that_was_not_recorded_is_named(tmp_path):
    result = draw(tmp_path, "--signals", "clk,cuont", "--until", "10")
    assert result.returncode == 2
    assert "cuont" in result.stderr


def test_a_missing_recording_is_named():
    command = [sys.executable, ROOT / "tools" / "waves.py", "absent.fst", "--signals", "clk", "--until", "10", "--title", "t"]
    result = subprocess.run(command, capture_output=True, text=True)
    assert result.returncode == 2
    assert "absent.fst" in result.stderr and "WAVES=1" in result.stderr
