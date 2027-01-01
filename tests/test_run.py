"""tools/run.py on small labs: one good, the rest built to fail."""

import functools
import json
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FIX = ROOT / "tests" / "fixtures"


@functools.cache
def run(name):
    return subprocess.run(
        [sys.executable, str(ROOT / "tools" / "run.py"), str(FIX / name)],
        cwd=ROOT,
        capture_output=True,
        text=True,
    )


def fails_with(name, message):
    r = run(name)
    assert message in r.stdout, r.stdout + r.stderr
    assert r.returncode == 1


def test_good_design_passes():
    r = run("good")
    assert r.returncode == 0, r.stdout + r.stderr
    record = json.loads((FIX / "good" / "passed.json").read_text())
    assert "tests/fixtures/good/counter.vhd" in record["files"]
    assert {"verilator", "nvc", "ghdl", "yosys"} <= set(record["tools"])


def test_bug_the_test_misses_fails():
    fails_with("blind", "bug not caught")


def test_bug_that_does_not_compile():
    fails_with("broken", "bug did not run")


def test_bug_that_only_warns_still_runs():
    r = run("warns")
    assert "choose_bug.sv: caught" in r.stdout, r.stdout + r.stderr


def test_bug_that_a_check_in_the_design_stops():
    r = run("warns")
    assert "choose_unique.sv: caught by a check in the design" in r.stdout, r.stdout + r.stderr
    assert r.returncode == 0


def test_zero_tests_is_a_failure():
    fails_with("empty", "no tests ran")


def test_failure_leaves_no_record():
    record = FIX / "blind" / "passed.json"
    record.write_text("{}")
    run.cache_clear()
    assert run("blind").returncode == 1
    assert not record.exists()


def test_a_file_edited_during_the_run_is_not_recorded():
    lab = ROOT / "build" / "edited-lab"
    shutil.rmtree(lab, ignore_errors=True)
    lab.mkdir(parents=True)
    for name in ("counter.sv", "counter.vhd", "test_counter.py"):
        shutil.copy(FIX / "good" / name, lab)
    (lab / "lab.toml").write_text(
        """[[design]]
top = "counter"
sv = ["build/edited-lab/counter.sv"]
vhdl = ["build/edited-lab/counter.vhd"]
test = "build/edited-lab/test_counter.py"
simulators = ["icarus"]
"""
    )
    edit = f"with open({str(lab / 'counter.sv')!r}, 'a') as design:\n    design.write('// edited\\n')\n"
    with open(lab / "test_counter.py", "a") as test:
        test.write("\n" + edit)
    r = run(lab)
    assert "changed during the run: build/edited-lab/counter.sv" in r.stdout, r.stdout + r.stderr
    assert r.returncode == 1
    assert not (lab / "passed.json").exists()


def test_languages_that_differ_are_not_equivalent():
    fails_with("differ", "unproven $equiv")


def test_languages_that_use_different_clock_edges_are_not_equivalent():
    fails_with("edge", "unproven $equiv")


def test_a_register_inside_the_design_is_compared():
    r = run("chain")
    assert r.returncode == 0, r.stdout + r.stderr


def test_a_register_inside_the_design_on_another_edge_is_caught():
    fails_with("chain_edge", "unproven $equiv")


def test_registers_inside_generated_copies_are_paired():
    r = run("copies")
    assert r.returncode == 0, r.stdout + r.stderr
    assert "equiv  holds sv = vhdl" in r.stdout


def test_verilator_starts_registers_at_a_random_value():
    r = run("unset")
    assert r.returncode == 0, r.stdout + r.stderr


def test_a_latch_nobody_asked_for_is_a_failure():
    fails_with("latch", "FAIL  synth  line sv")
    fails_with("latch", "FAIL  synth  line_star sv")


def test_only_gates_are_counted_when_modules_hold_modules():
    r = run("nested")
    assert "synth  all3 sv: 2 cells" in r.stdout, r.stdout + r.stderr
    assert r.returncode == 0


def test_a_waived_warning_does_not_stop_the_simulation():
    r = run("waived")
    assert "pass  sim    keeper verilator" in r.stdout, r.stdout + r.stderr
    assert r.returncode == 0


def test_a_design_in_vhdl_2019_passes_every_stage():
    r = run("views")
    assert r.returncode == 0, r.stdout + r.stderr


def test_lint_leaves_out_a_tool_the_design_does_not_name():
    r = run("one_simulator")
    assert "pass  lint   any_type nvc" in r.stdout, r.stdout + r.stderr
    assert "any_type ghdl" not in r.stdout
    assert r.returncode == 0


def test_a_vhdl_design_inside_a_systemverilog_top_is_converted():
    r = run("mixed")
    assert r.returncode == 0, r.stdout + r.stderr
    assert "sim    holder verilator: 1 of 1 tests passed" in r.stdout
    assert "sim    holder icarus: 1 of 1 tests passed" in r.stdout
    assert "bug    holder verilator holder_bug.sv: caught" in r.stdout
    record = json.loads((FIX / "mixed" / "passed.json").read_text())
    assert "tests/fixtures/mixed/step.vhd" in record["files"]
    assert "ghdl" in record["tools"]


def test_a_systemverilog_design_inside_a_vhdl_top_runs_under_its_own_name():
    r = run("mixed")
    assert "pass  convert holder-in-vhdl holder" in r.stdout, r.stdout + r.stderr
    assert "pass  sim    holder-in-vhdl icarus" in r.stdout
    assert "pass  gates  holder-in-vhdl" in r.stdout


def test_two_designs_with_one_name_are_refused():
    r = run("same_name")
    assert r.returncode == 2
    assert "two designs are named step" in r.stdout + r.stderr


def test_a_vhdl_design_that_does_not_convert_is_a_failure():
    fails_with("mixed_broken", "FAIL  convert holder step")
    fails_with("mixed_broken", 'no declaration for "b"')


def test_a_vhdl_standard_the_tools_lack_is_refused():
    r = run("wrong_standard")
    assert r.returncode == 2
    assert "views: no VHDL standard 2015" in r.stdout


def test_a_design_that_meets_its_clock_passes():
    r = run("timed")
    assert "pass  timing counter sv: " in r.stdout, r.stdout + r.stderr
    assert "pass  timing counter vhdl: " in r.stdout
    assert r.returncode == 0


def test_a_design_that_misses_its_clock_fails():
    fails_with("slow", "FAIL  timing counter sv")
    fails_with("slow", "FAIL  timing counter vhdl")
    fails_with("slow", " MHz, goal 2000 MHz")


def test_a_design_is_checked_once_for_each_setting():
    r = run("sized")
    assert r.returncode == 0, r.stdout + r.stderr
    for width in (4, 12):
        for simulator in ("verilator", "icarus", "nvc", "ghdl"):
            assert f"sim    invert WIDTH={width} {simulator}: 1 of 1 tests passed" in r.stdout
            log = ROOT / "build" / "sized" / f"invert-WIDTH{width}" / f"sim-{simulator}" / "log.txt"
            assert f"the width is {width}" in log.read_text()
        for language in ("sv", "vhdl"):
            assert f"synth  invert WIDTH={width} {language}: {width} cells" in r.stdout
        assert f"equiv  invert WIDTH={width} sv = vhdl" in r.stdout


def test_a_bug_is_tried_at_the_setting_it_names():
    assert "bug    invert WIDTH=12 icarus invert_bug.sv: caught" in run("sized").stdout
    assert "bug    invert WIDTH=4" not in run("sized").stdout


def test_a_bug_that_names_no_setting_is_tried_at_the_first():
    r = run("wrong_size")
    assert r.returncode == 1
    assert "FAIL  bug    invert WIDTH=4 icarus invert_bug.sv" in r.stdout
    assert "bug not caught" in r.stdout


def test_a_bug_with_a_setting_the_design_lacks_is_refused():
    r = run("no_such_size")
    assert r.returncode == 2
    assert "invert: no setting WIDTH=12 for the bug" in r.stdout


def test_the_gates_of_both_languages_run_the_test():
    r = run("gates")
    assert r.returncode == 0, r.stdout + r.stderr
    assert "pass  gates  third sv: 1 of 1 tests passed" in r.stdout
    assert "pass  gates  third vhdl: 1 of 1 tests passed" in r.stdout


def test_the_cells_of_an_fpga_run_the_test_too():
    r = run("gates")
    assert "pass  gates  third sv ice40: 1 of 1 tests passed" in r.stdout
    assert "pass  gates  third vhdl ice40: 1 of 1 tests passed" in r.stdout


def test_gate_cells_have_to_be_known():
    r = run("gates_unknown")
    assert r.returncode == 2
    assert "unknown gate cells xilinx" in r.stdout + r.stderr


def test_a_bug_names_cells_the_lab_builds():
    r = run("gates_unlisted")
    assert r.returncode == 2
    assert "names cells that `gates` doesn't list: ice40" in r.stdout + r.stderr


def test_a_bug_only_the_gates_show():
    r = run("gates")
    assert "pass  gates  third sv third_promise.sv: passes as source, caught in the gates" in r.stdout
    assert "pass  bug" not in r.stdout


def test_a_gates_bug_the_gates_do_not_show_fails():
    fails_with("gates_agree", "bug not caught in the gates")


def test_a_gates_bug_the_source_already_shows_fails():
    fails_with("gates_too_late", "the source already fails its test")


def test_a_gates_bug_needs_the_gates_stage():
    r = run("gates_off")
    assert r.returncode == 2
    assert "third: a bug found in the gates needs gates = true" in r.stdout


def test_a_table_read_from_a_file_becomes_a_block_ram():
    r = run("table")
    assert r.returncode == 0, r.stdout + r.stderr
    for simulator in ("verilator", "icarus", "nvc", "ghdl"):
        assert f"pass  sim    squares {simulator}" in r.stdout, r.stdout
    assert "pass  ram    squares sv: 1 block RAM" in r.stdout, r.stdout
    assert "pass  ram    squares vhdl: 1 block RAM" in r.stdout
    for language in ("sv", "vhdl"):
        assert f"pass  timing squares {language}: " in r.stdout, r.stdout
        placed = ROOT / "build" / "table" / "squares" / f"timing-{language}" / "gates.json"
        assert '"type": "SB_RAM40_4K"' in placed.read_text(), "the timing is that of flip-flops"


def test_the_wrong_number_of_block_rams_fails():
    fails_with("two_rams", "FAIL  ram    squares sv")
    fails_with("two_rams", "1 block RAM, goal 2")


def test_coverage_reports_every_kind_it_measures():
    r = run("covered")
    assert r.returncode == 0, r.stdout
    assert "pass  coverage counter verilator: line 100.0 %" in r.stdout
    assert "pass  coverage counter nvc: statement 100.0 %, branch 100.0 %, toggle" in r.stdout
    assert "average" not in r.stdout


def test_coverage_keeps_the_source_with_its_counts():
    run("covered")
    marked = ROOT / "build" / "covered" / "counter" / "coverage-verilator" / "annotated" / "counter.sv"
    assert "point: type=branch" in marked.read_text()


def test_coverage_does_not_count_the_random_start():
    run("still")
    marked = ROOT / "build" / "still" / "holder" / "coverage-verilator" / "annotated" / "holder.sv"
    bits = [line for line in marked.read_text().splitlines() if "comment=q[" in line]
    assert len(bits) == 16
    assert all(line.startswith("-000000") for line in bits), bits


def test_coverage_below_its_goal_fails():
    fails_with("half_covered", "branch 83.3 % is below the goal of 100 %")


def test_coverage_of_a_kind_the_simulator_does_not_measure_fails():
    fails_with("wrong_kind", "nvc gives no figure for line")


def test_coverage_leaves_nothing_beside_the_labs():
    run("half_covered")
    assert not (ROOT / "work").exists()


def test_a_check_inside_the_design_fails_the_run_in_every_simulator():
    r = run("own_check")
    assert r.returncode == 1
    for simulator in ("verilator", "icarus", "nvc", "ghdl"):
        assert f"FAIL  sim    limit {simulator}" in r.stdout, r.stdout + r.stderr
    assert r.stdout.count("a check in the design fired") == 4, r.stdout


def test_a_bug_that_only_a_check_in_the_design_sees_is_caught():
    r = run("own_check")
    for simulator in ("verilator", "icarus", "nvc", "ghdl"):
        assert f"pass  bug    limit {simulator}" in r.stdout, r.stdout + r.stderr
    assert r.stdout.count("caught by a check in the design") == 4, r.stdout


def test_a_check_in_the_design_leaves_no_trace_in_the_circuit():
    done = run("check_synthesized")
    assert done.returncode == 0, done.stdout
    assert "pass  equiv  below sv = vhdl" in done.stdout


def test_random_numbers_of_python_repeat():
    r = run("seeded")
    assert r.returncode == 0, r.stdout + r.stderr


def test_an_error_in_the_log_of_a_passing_test_is_reported():
    r = run("logged_error")
    assert r.returncode != 0, r.stdout + r.stderr
    assert "a passing test logged an error" in r.stdout, r.stdout


def test_a_call_that_a_library_is_going_to_remove_is_reported():
    r = run("deprecated_call")
    assert r.returncode != 0, r.stdout + r.stderr
    assert "a passing test used a deprecated call" in r.stdout, r.stdout
