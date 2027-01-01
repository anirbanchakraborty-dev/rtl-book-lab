"""The search for clock crossings in a finished netlist."""

import sys
from pathlib import Path

LAB = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(LAB / "tools"))

from crossings import crossings  # noqa: E402

CDC = "hdl/sv/clock-domain-crossing/"
FIFO = "hdl/sv/asynchronous-fifo/"
PARTS = [CDC + "synchronizer.sv", CDC + "bitwise_crossing.sv", FIFO + "gray_counter.sv", FIFO + "async_fifo.sv"]


def found(top, files):
    return {(c.source, c.target): c.verdict for c in crossings(top, [LAB / f for f in files])}


def test_pointers_are_synchronized_and_the_memory_is_not():
    result = found("async_fifo", PARTS)
    safe = [names for names, verdict in result.items() if verdict == "synchronized"]
    assert len(safe) == 8  # two pointers of four bits
    rest = {source.split("[")[0] for (source, _), verdict in result.items() if verdict != "synchronized"}
    assert rest == {"mem", "rd_ptr"}  # the memory is read at the output, with the address of the other side


def test_a_single_register_is_reported():
    result = found("async_fifo", ["hdl/bugs/clock-domain-crossing/synchronizer.sv", *PARTS[1:]])
    assert "single register" in result.values()


def test_logic_in_front_of_the_first_register_is_reported(tmp_path):
    design = tmp_path / "mixed.sv"
    design.write_text("""
module mixed (input logic a_clk, input logic b_clk, input logic x, input logic y, output logic q);
  logic a, b, first;
  always_ff @(posedge a_clk) {a, b} <= {x, y};
  always_ff @(posedge b_clk) {q, first} <= {first, a & b};
endmodule
""")
    result = {c.target: c.verdict for c in crossings("mixed", [design])}
    assert set(result.values()) == {"through logic"}


def test_one_clock_has_no_crossings():
    assert found("gray_counter", [PARTS[2]]) == {}
