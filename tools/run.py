"""Run a lab through its checks, and record what passed.

    uv run tools/run.py <slug>                 every stage, then the record
    uv run tools/run.py <slug> --fast          leave out equiv, proof, timing, mutants, judge and UVM
    uv run tools/run.py <slug> --stage lint    one stage only

A lab is a folder in labs/ holding a lab.toml; a path to such a folder works
too. Exit 0 only when every stage run has passed, 1 when one failed, 2 when the
lab itself cannot be read. Only a complete run writes passed.json, and any
failure removes it.
"""

import argparse
import dataclasses
import datetime
import hashlib
import itertools
import json
import os
import re
import shutil
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import lab
import uvm
import vhdl_library

ROOT = lab.ROOT
STAGES = ["lint", "sim", "bug", "bench", "coverage", "synth", "ram", "gates", "equiv", "proof", "timing", "mutants", "judge"]
SLOW = {"equiv", "proof", "timing", "mutants", "judge"}
LIMIT = 900  # seconds before one tool is given up on
LONG = 7200  # for the mutants, whose number the reader may raise
VERSION = {
    "verilator": ["verilator", "--version"],
    "icarus": ["iverilog", "-V"],
    "nvc": ["nvc", "--version"],
    "ghdl": ["ghdl", "--version"],
    "yosys": ["yosys", "-V"],
    "sv2v": ["sv2v", "--version"],
    "sby": ["sby", "--version"],
}

# The line each simulator prints when an assertion written inside the design fires. Only Verilator stops there;
# with the others the test goes on and can pass.
# A library may log an error and go on, and the test still passes.
LOGGED = re.compile(r"\bERROR\b")
# A call that works today and is gone in a later version of the library.
DEPRECATED = re.compile(r"\bDeprecationWarning\b")
FIRED = {
    "verilator": re.compile(r"Assertion failed in"),
    "icarus": re.compile(r"^(ERROR|FATAL): \S+:\d+:", re.MULTILINE),
    "nvc": re.compile(r"^[*]{2} (Error|Failure): \d+\w+[+]\d+:", re.MULTILINE),
    "ghdl": re.compile(r":@\w+:\((psl )?assertion (error|failure)\):"),
}


class Lab:
    def __init__(self, folder):
        self.folder = folder
        self.designs, self.testbenches = lab.load(folder)
        self.build = ROOT / "build" / folder.name
        self.used = set()

    def workspace(self, *names):
        """An empty build folder, so that nothing old can look like a result."""
        path = self.build.joinpath(*names)
        shutil.rmtree(path, ignore_errors=True)
        path.mkdir(parents=True)
        return path

    def tool(self, command, folder, cwd=ROOT, limit=LIMIT):
        """Run one command, keep its output, and return (passed, output)."""
        self.used.add(command[0])
        try:
            done = subprocess.run(
                [str(part) for part in command],
                cwd=cwd,
                stdin=subprocess.DEVNULL,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                errors="replace",
                timeout=limit,
            )
            passed, output = done.returncode == 0, done.stdout
        except FileNotFoundError:
            passed, output = False, f"{command[0]} is not installed\n"
        except subprocess.TimeoutExpired:
            passed, output = False, f"{command[0]} ran for more than {limit} s\n"
        with open(folder / "log.txt", "a") as log:
            log.write("$ " + " ".join(str(part) for part in command) + "\n" + output)
        return passed, output


def absolute(names):
    return [ROOT / name for name in names]


def tail(output, lines=12):
    return "\n".join("      " + line for line in output.strip().splitlines()[-lines:])


def options(flag, design):
    """The design's parameters as a tool takes them on its command line."""
    return [flag + pair for pair in lab.setting(design.parameters)]


# Each stage yields jobs: a label, and a function returning (passed, detail).


def lint(run, design):
    if design.sv and "verilator" in design.simulators:

        def verilator():
            return run.tool(
                ["verilator", "--lint-only", "-Wall", "--timing", *design.waived(), *options("-G", design)]
                + ["--top-module", design.top, *absolute(design.sources("sv"))],
                run.workspace(design.folder, "lint-verilator"),
            )

        yield f"{design.label} verilator", verilator
    if design.vhdl:

        def nvc():
            folder = run.workspace(design.folder, "lint-nvc")
            return run.tool(
                ["nvc", design.standard("nvc"), f"--work=work:{folder / 'work'}", "-a", *absolute(design.vhdl)], folder
            )

        def ghdl():
            folder = run.workspace(design.folder, "lint-ghdl")
            return run.tool(["ghdl", "-a", design.standard("ghdl"), f"--workdir={folder}", *absolute(design.vhdl)], folder)

        if "nvc" in design.simulators:
            yield f"{design.label} nvc", nvc
        if "ghdl" in design.simulators:
            yield f"{design.label} ghdl", ghdl


def simulation(run, design, simulator, files, folder, warnings_stop=True, coverage=False):
    """One simulation: (did it build, its results, its output)."""
    run.used.add(simulator)
    place_data(design, folder)
    job = {
        "simulator": simulator,
        "files": files,
        "top": design.top,
        "test": design.test,
        "build": str(folder),
        "warnings_stop": warnings_stop,
        "coverage": coverage,
        "waived": design.waived(),
        "parameters": design.parameters,
        "standard": design.standard(simulator),
    }
    _, output = run.tool([sys.executable, ROOT / "tools" / "lab.py", json.dumps(job)], folder)
    return (folder / "built").exists(), lab.read_results(folder / "results.xml"), output


def sim(run, design):
    if not design.test:
        return
    for language in ("sv", "vhdl"):
        for simulator in design.simulators_for(language):

            def job(language=language, simulator=simulator):
                folder = run.workspace(design.folder, f"sim-{simulator}")
                built, results, output = simulation(run, design, simulator, design.sources(language), folder)
                if not built:
                    return False, "did not build\n" + output
                if results.ran == 0:
                    return False, output + "\nno tests ran"
                if FIRED[simulator].search(output):
                    return False, output + "\na check in the design fired"
                if results.failed == 0 and LOGGED.search(output):
                    return False, output + "\na passing test logged an error"
                if results.failed == 0 and DEPRECATED.search(output):
                    return False, output + "\na passing test used a deprecated call"
                return results.failed == 0, f"{results.passed} of {results.ran} tests passed\n" + (
                    output if results.failed else ""
                )

            yield f"{design.label} {simulator}", job


def bug(run, design):
    for index, entry in enumerate(design.bugs):
        if "found" in entry:
            continue  # the gates stage looks for this one
        for simulator in design.simulators_for_bug(entry):

            def job(entry=entry, simulator=simulator, index=index):
                folder = run.workspace(design.folder, f"bug-{index}-{simulator}")
                built, results, output = simulation(
                    run, design, simulator, design.with_bug(entry), folder, warnings_stop=False
                )
                if not built or results.ran == 0:
                    return False, output + "\nbug did not run"
                if results.assertion_failures == 0 and FIRED[simulator].search(output):
                    return True, "caught by a check in the design"
                if results.failed == 0:
                    return False, "bug not caught"
                if results.assertion_failures == 0:
                    return False, output + "\nthe test broke on the bug without an assertion failing"
                return True, "caught"

            yield f"{design.label} {simulator} {design.bug_name(entry)}", job


# What NVC and GHDL print for `report "pass"`, and for a report or an assertion of severity error or failure.
# OSVVM writes its own lines, which begin with %%, and the lines of UVVM begin with UVVM:.
REPORTED_PASS = re.compile(
    r"(\*\* Note: .*|\(report note\)): pass\b|^%% .* DONE +PASSED |^UVVM: +>> Simulation SUCCESS: ", re.MULTILINE
)
VHDL_FAILURE = re.compile(
    r"\*\* (Error|Failure|Fatal): \d+(?!.*out of memory)|\((report|assertion) (error|failure)\)"
    r"|^%% .* Alert +(ERROR|FAILURE) |^UVVM: \*\*\* +(ERROR|FAILURE) #",
    re.MULTILINE,
)


def program(run, testbench, sources, folder, warnings_stop=True):
    """Build a SystemVerilog testbench into a program and run it. Returns (built, ended well, output)."""
    command = ["verilator", "--binary", "--timing", "--assert", "-Wall", "--quiet", "--timescale", "1ns/1ps"]
    command += ["--x-initial", "unique", *testbench.waived(), "--top-module", testbench.top]
    command += ["--Mdir", folder / "work", "-o", testbench.top, *([] if warnings_stop else ["-Wno-fatal"])]
    waves = ["+waves"] if os.environ.get("WAVES") else []
    if waves:
        command.append("--trace-vcd")
    if testbench.coverage:
        command.append("--coverage-user")
    if testbench.points:
        command += ["--coverage-line", "--coverage-toggle"]
    if testbench.uvm:
        fetched, output = uvm.fetch(run, folder)
        if not fetched:
            return False, False, output
        command += uvm.build_options()
    for name in testbench.data:
        shutil.copy(ROOT / name, folder)
    for name in testbench.link:
        command += ["-LDFLAGS", f"-l{name}"]
    built, output = run.tool([*command, *absolute([*sources, *testbench.tb, *testbench.c])], folder)
    if not built:
        return False, False, output
    if testbench.uvm:
        return True, *uvm_tests(run, testbench, folder, waves)
    start = [folder / "work" / testbench.top, "+verilator+rand+reset+2", "+verilator+seed+7", *waves]
    ended, output = run.tool(start, folder, cwd=folder)
    return True, ended, output


def uvm_tests(run, testbench, folder, waves):
    """Run the program once for each of its UVM tests, until one fails. Returns (all passed, output)."""
    for test in testbench.uvm:
        place = folder / test
        place.mkdir()
        for name in testbench.data:
            shutil.copy(ROOT / name, place)
        start = [folder / "work" / testbench.top, "+verilator+rand+reset+2", "+verilator+seed+7", *waves]
        ended, output = run.tool([*start, f"+UVM_TESTNAME={test}", "+UVM_NO_RELNOTES"], place, cwd=place)
        passed, counts = uvm.verdict(output)
        if not ended or not passed:
            return False, output + f"\n{test}: {counts}"
    return True, "pass: " + ", ".join(testbench.uvm)


def vhdl_program(run, testbench, simulator, sources, folder):
    """Analyze, elaborate and run a testbench written in VHDL. Returns (built, ended well, output)."""
    for name in testbench.data:
        shutil.copy(ROOT / name, folder)
    standard, sources = testbench.standard(simulator), absolute(sources)
    found, loaded = [], []
    if testbench.c:
        libraries = [f"-l{name}" for name in testbench.link]
        command = ["c++", "-std=c++17", "-Wall", "-shared", "-fPIC", "-o", folder / "model.so", *absolute(testbench.c), *libraries]
        built, output = run.tool(command, folder)
        if not built:
            return False, False, output
        loaded = ["--load=./model.so"]
    for name in testbench.libraries:
        ready, output = vhdl_library.provide(run, name, simulator, folder)
        if not ready:
            return False, False, output
        found += vhdl_library.options(name, simulator)
    if simulator == "nvc":
        library = f"--work=work:{folder / 'work'}"
        steps = [["nvc", standard, library, *found, *step] for step in (["-a", *sources], ["-e", testbench.top])]
        start = ["nvc", standard, library, *found, *loaded, "-r", testbench.top]
    else:
        options = [standard, f"--workdir={folder}", *found]
        steps = [["ghdl", "-a", *options, *sources], ["ghdl", "-e", *options, testbench.top]]
        start = ["ghdl", "-r", *options, testbench.top]
    for step in steps:
        built, output = run.tool(step, folder, cwd=folder)
        if not built:
            return False, False, output
    ended, output = run.tool(start, folder, cwd=folder)
    return True, ended, output


def vhdl_bench(run, testbench):
    """Run a testbench written in VHDL on its design, then on each planted bug, in every simulator it names."""
    for simulator in testbench.simulators:

        def job(simulator=simulator):
            folder = run.workspace(testbench.top, simulator)
            built, ended, output = vhdl_program(run, testbench, simulator, testbench.vhdl, folder)
            if not built or not ended:
                return False, output
            if not REPORTED_PASS.search(output):
                return False, output + "\nthe program ended without reporting pass"
            return True, "pass"

        yield f"{testbench.label} {simulator}", job

        for index, entry in enumerate(testbench.bugs):

            def bug_job(simulator=simulator, entry=entry, index=index):
                folder = run.workspace(testbench.top, f"{simulator}-bug-{index}")
                built, ended, output = vhdl_program(run, testbench, simulator, entry["files"], folder)
                if not built:
                    return False, output + "\nbug did not run"
                if VHDL_FAILURE.search(output):
                    return True, "caught"
                if ended and REPORTED_PASS.search(output):
                    return False, "bug not caught"
                return False, output + "\nthe program broke on the bug without an error of its own"

            yield f"{testbench.label} {simulator} {testbench.bug_name(entry)}", bug_job


def bench(run, testbench):
    """Run a testbench on its design, then on each planted bug."""
    if isinstance(testbench, lab.VhdlBench):
        yield from vhdl_bench(run, testbench)
        return

    def job():
        folder = run.workspace(testbench.top, "bench")
        built, ended, output = program(run, testbench, testbench.sv, folder)
        if not built or not ended:
            return False, output
        said = re.search(r"^pass\b.*", output, re.MULTILINE)
        if not said:
            return False, output + "\nthe program ended without a line that begins with pass"
        return True, said.group()

    yield testbench.label, job

    for index, entry in enumerate(testbench.bugs):

        def bug_job(entry=entry, index=index):
            folder = run.workspace(testbench.top, f"bug-{index}")
            built, ended, output = program(run, testbench, entry["files"], folder, warnings_stop=False)
            if not built:
                return False, output + "\nbug did not run"
            counted = re.search(r"^(\w+): \d+ errors, \d+ fatal$", output, re.MULTILINE)
            if testbench.uvm and counted:
                return True, f"caught by {counted.group(1)}"
            if FIRED["verilator"].search(output):
                return True, "caught"
            if ended and re.search(r"^pass\b", output, re.MULTILINE):
                return False, "bug not caught"
            return False, output + "\nthe program broke on the bug without an error of its own"

        yield f"{testbench.label} {testbench.bug_name(entry)}", bug_job


def coverage(run, design):
    """The test once more with coverage switched on, and its figures against the goals."""
    for simulator, goals in design.coverage.items():

        def job(simulator=simulator, goals=goals):
            folder = run.workspace(design.folder, f"coverage-{simulator}")
            files = design.sources(lab.LANGUAGE[simulator])
            built, results, output = simulation(run, design, simulator, files, folder, coverage=True)
            if not built or results.ran == 0 or results.failed:
                return False, output + "\nthe test did not pass, so its coverage says nothing"
            if simulator == "verilator":
                data = folder / "coverage.dat"
                annotate = ["--annotate", folder / "annotated", "--annotate-all", "--annotate-min", "1"]
                run.tool(["verilator_coverage", *annotate, "--annotate-points", data], folder)
                passed, output = run.tool(["verilator_coverage", "--report", "summary", data], folder)
            else:
                report = ["nvc", "--cover-report", "-o", folder / "report", folder / "coverage.ncdb"]
                passed, output = run.tool(report, folder, cwd=folder)  # NVC makes a library where it starts
            if not passed:
                return False, output
            # A kind with nothing to cover is left out. NVC prints a figure for the top first, then one for each part.
            found = {}
            for kind, reached, total in re.findall(r"(\w+)\s*:\s+[\d.]+\s*%\s*\(\s*(\d+)/\s*(\d+)\)", output):
                if int(total) and kind != "average":
                    found.setdefault(kind, 100 * int(reached) / int(total))
            for kind, goal in goals.items():
                if kind not in found:
                    return False, f"{simulator} gives no figure for {kind}"
                if found[kind] < goal:
                    return False, f"{kind} {found[kind]:.1f} % is below the goal of {goal} %"
            return True, ", ".join(f"{kind} {percent:.1f} %" for kind, percent in found.items())

        yield f"{design.label} {simulator}", job


PREPARE = "hierarchy -check -top {top}; proc; flatten; check -assert; memory_map; opt_clean"


def place_data(design, folder):
    """Copy the files a design reads to the folder its tools run from."""
    for path in absolute(design.data):
        shutil.copy(path, folder)


def verilog_from_vhdl(run, design, files, top, generics, folder, target):
    """Have GHDL write one VHDL design, with its generics fixed, as Verilog."""
    passed, output = run.tool(
        ["ghdl", "-a", design.standard("ghdl"), f"--workdir={folder}", *absolute(files)], folder, cwd=folder
    )
    if not passed:
        return False, output
    # GHDL writes the Verilog to standard output and its notes to standard error.
    with open(target, "w") as verilog, open(folder / "ghdl-notes.txt", "w") as notes:
        done = subprocess.run(
            # An assertion checks the circuit and is no part of it, so --no-formal leaves it out.
            ["ghdl", "synth", "--no-formal", design.standard("ghdl"), f"--workdir={folder}", "--out=verilog"]
            + ["-g" + pair for pair in lab.setting(generics)]
            + [top],
            cwd=folder,
            stdout=verilog,
            stderr=notes,
            timeout=LIMIT,
        )
    return done.returncode == 0, (folder / "ghdl-notes.txt").read_text()


def convert(run, design):
    """Turn the VHDL designs inside a SystemVerilog one into Verilog: (which, passed, output) of each."""
    for entry in design.converted:
        folder = run.workspace(design.folder, f"converted-{entry['top']}")
        target = folder / f"{entry['top']}.v"
        passed, output = verilog_from_vhdl(
            run, design, entry["vhdl"], entry["top"], entry.get("generics", {}), folder, target
        )
        design.made.append(str(target))
        yield entry["top"], passed, output


def netlist(run, design, language, folder, memories=False):
    """Read one language into Yosys and leave the prepared design in RTLIL.

    A memory becomes flip-flops here, unless `memories` asks to keep it whole.
    """
    place_data(design, folder)
    prepare = PREPARE.replace("memory_map; ", "") if memories else PREPARE
    source = folder / "source.v"
    chosen = "".join(f"chparam -set {name} {value} {design.top}; " for name, value in design.parameters.items())
    script = "{read}; " + prepare.format(top=design.top) + f"; write_rtlil {folder / 'design.il'}"
    if language == "vhdl":
        passed, output = verilog_from_vhdl(run, design, design.vhdl, design.top, design.parameters, folder, source)
        if not passed:
            return False, output
        return run.tool(["yosys", "-q", "-p", script.format(read=f"read_verilog {source}")], folder, cwd=folder)
    files = " ".join(str(path) for path in absolute(design.sources("sv")))
    passed, output = run.tool(["yosys", "-q", "-p", script.format(read=f"read_verilog -sv {files}; {chosen}")], folder, cwd=folder)
    # sv2v would turn always_comb into always @*, for which Yosys only warns of a latch.
    if "Latch inferred" in output:
        return False, output
    if passed:
        return passed, output
    # Yosys reads part of SystemVerilog. sv2v rewrites the rest as Verilog.
    converted, notes = run.tool(["sv2v", f"--write={source}", *absolute(design.sources("sv"))], folder, cwd=folder)
    if not converted:
        return False, output + notes
    passed, output = run.tool(["yosys", "-q", "-p", script.format(read=f"read_verilog {source}; {chosen}")], folder, cwd=folder)
    return passed and "Latch inferred" not in output, output


def synth(run, design):
    for language in ("sv", "vhdl"):
        if not design.synthesis or not design.sources(language):
            continue

        def job(language=language):
            folder = run.workspace(design.folder, f"synth-{language}")
            passed, output = netlist(run, design, language, folder)
            if not passed:
                return False, output
            script = (
                f"read_rtlil {folder / 'design.il'}; synth -top {design.top}; check -assert; "
                "delete t:$scopeinfo; stat"  # records of module names, which are not gates
            )
            passed, output = run.tool(["yosys", "-p", script], folder)
            cells = re.findall(r"^\s+(\d+)\s.*\bcells$", output, re.M)
            return passed, f"{cells[-1] if cells else 0} cells" if passed else output

        yield f"{design.label} {language}", job


def ram(run, design):
    """Count the block RAMs that an iCE40 needs for the design's memories."""
    for language in ("sv", "vhdl"):
        if not design.block_rams or not design.sources(language):
            continue

        def job(language=language):
            folder = run.workspace(design.folder, f"ram-{language}")
            passed, output = netlist(run, design, language, folder, memories=True)
            if not passed:
                return False, output
            script = f"read_rtlil {folder / 'design.il'}; synth_ice40 -top {design.top}; stat"
            passed, output = run.tool(["yosys", "-p", script], folder)
            if not passed:
                return False, output
            report = output[output.rindex("Printing statistics") :]
            found = re.search(r"^\s+(\d+)\s+SB_RAM40_4K$", report, re.M)
            count = int(found[1]) if found else 0
            message = f"{count} block RAM{'' if count == 1 else 's'}"
            if count != design.block_rams:
                return False, f"{message}, goal {design.block_rams}\n"
            return True, message

        yield f"{design.label} {language}", job


def gate_simulation(run, design, language, folder, cells):
    """Run the test on the gates made from one language: (did it build, its results, its output)."""
    # An FPGA has block RAMs, so its netlist is made from whole memories.
    passed, output = netlist(run, design, language, folder, memories=cells == "ice40")
    if not passed:
        return False, lab.Results(), output
    gates = folder / "gates.v"
    command = {"generic": "synth", "ice40": "synth_ice40"}[cells]
    script = f"read_rtlil {folder / 'design.il'}; {command} -top {design.top}; write_verilog -noattr {gates}"
    passed, output = run.tool(["yosys", "-q", "-p", script], folder)
    if not passed:
        return False, lab.Results(), output
    # The gates have their final size, and no parameter is left to set.
    fixed = dataclasses.replace(design, parameters={})
    sources = [str(gates)]
    if cells == "ice40":
        found, output = run.tool(["yosys-config", "--datdir/ice40/cells_sim.v"], folder)
        if not found:
            return False, lab.Results(), output
        sources.append(output.strip())
    return simulation(run, fixed, "icarus", sources, folder)


def gates(run, design):
    """Run the design's test on its gates, and find the bugs that only the gates show."""
    for cells, language in itertools.product(design.cell_sets, ("sv", "vhdl")):
        if not design.sources(language):
            continue
        name = language if cells == "generic" else f"{language} {cells}"

        def job(language=language, cells=cells, name=name):
            folder = run.workspace(design.folder, f"gates-{name.replace(' ', '-')}")
            built, results, output = gate_simulation(run, design, language, folder, cells)
            if not built or results.ran == 0:
                return False, output + "\nthe gates did not run"
            return results.failed == 0, f"{results.passed} of {results.ran} tests passed\n" + (
                output if results.failed else ""
            )

        yield f"{design.label} {name}", job

    for index, entry in enumerate(design.bugs):
        if "found" not in entry:
            continue

        def bug_job(entry=entry, index=index):
            language = entry["language"]
            for simulator in design.simulators_for_bug(entry):
                folder = run.workspace(design.folder, f"gates-bug-{index}-{simulator}")
                built, results, output = simulation(
                    run, design, simulator, design.with_bug(entry), folder, warnings_stop=False
                )
                if not built or results.ran == 0:
                    return False, output + "\nbug did not run"
                if results.failed:
                    return False, output + "\nthe source already fails its test"
            planted = dataclasses.replace(design, bugs=[], **{language: entry["files"]})
            folder = run.workspace(design.folder, f"gates-bug-{index}")
            cells = entry.get("cells", design.cell_sets[0])
            built, results, output = gate_simulation(run, planted, language, folder, cells)
            if not built or results.ran == 0:
                return False, output + "\nthe gates did not run"
            if results.failed == 0:
                return False, "bug not caught in the gates"
            if results.assertion_failures == 0:
                return False, output + "\nthe test broke on the bug without an assertion failing"
            return True, "passes as source, caught in the gates"

        kind = " ".join(filter(None, (entry["language"], entry.get("cells"), design.bug_name(entry))))
        yield f"{design.label} {kind}", bug_job


def same_names(run, design, side):
    """Yosys commands that spell the registers inside generated copies one way.

    A register `r` of the part `u` in the generate block `g[0]` is `g[0].u.r` when
    SystemVerilog names it and `g[0]_u.r` when GHDL does. equiv_make pairs by name.
    """
    listing = side / "names.txt"
    script = f"read_rtlil {side / 'design.il'}; tee -q -o {listing} select -list {design.top}/w:*.*"
    passed, output = run.tool(["yosys", "-p", script], side)
    if not passed:
        raise RuntimeError(output)
    commands = [f"cd {design.top}"]
    for line in listing.read_text().split():
        name = line.partition("/")[2]
        path, _, register = name.rpartition(".")
        if "$" not in name and "." in path:
            commands.append(f"rename {name} {path.replace('.', '_')}.{register}")
    return "; ".join([*commands, "cd"])


def equiv(run, design):
    if not design.equivalence:
        return

    def job():
        folder = run.workspace(design.folder, "equiv")
        read = []
        for language, name in (("sv", "gold"), ("vhdl", "gate")):
            side = run.workspace(design.folder, "equiv", language)
            passed, output = netlist(run, design, language, side)
            if not passed:
                return False, output
            names = same_names(run, design, side)
            read.append(f"read_rtlil {side / 'design.il'}; {names}; rename {design.top} {name}")
        # equiv_* does not look at clocks, so clk2fflogic first turns each one
        # into ordinary logic that the comparison can see. opt_clean must not run
        # after equiv_make: it drops the match between two registers inside the design.
        script = "; ".join(read) + (
            "; clk2fflogic; equiv_make gold gate equiv; hierarchy -top equiv"
            "; equiv_simple -undef; equiv_induct -undef; equiv_status -assert"
        )
        passed, output = run.tool(["yosys", "-p", script], folder)
        return passed, "the two languages agree" if passed else output

    yield f"{design.label} sv = vhdl", job


def verdict(sby):
    """What a run of this .sby file has shown when it ends as the file expects."""
    option = dict(re.findall(r"^(mode|depth|expect)\s+(\w+)", sby, re.M))
    if option.get("expect") == "error":
        return "no input satisfies the assumptions, as expected"
    if option.get("expect") == "unknown":
        return "neither proved nor refuted, as expected"
    if option.get("expect") == "fail":
        return "a cover was not reached, as expected" if option["mode"] == "cover" else "a counterexample, as expected"
    if option["mode"] == "cover":
        return "every cover reached"
    depth = int(option.get("depth", 20))
    # A circuit without registers has no later step, so one step covers everything it can do.
    if option["mode"] == "bmc" and depth > 1:
        return f"no failure in {depth} steps"
    return "proved"


def right_reason(sby, output):
    """A file that expects an error means contradictory assumptions, and a typing mistake in the code is an error too."""
    return not re.search(r"^expect\s+error\b", sby, re.M) or "Assumptions are unsatisfiable" in output


def proof(run, design):
    for name in design.proof:

        def job(name=name):
            path = ROOT / name
            folder = run.workspace(design.folder, f"proof-{path.stem}")
            passed, output = run.tool(["sby", "-f", "-d", folder / "work", path.name], folder, cwd=path.parent)
            passed = passed and right_reason(path.read_text(), output)
            return passed, verdict(path.read_text()) if passed else output

        yield f"{design.label} {Path(name).name}", job


def timing(run, design):
    """Place and route the design in an iCE40 HX8K, and hold it to its clock goal in MHz."""
    for language in ("sv", "vhdl"):
        if not design.clock or not design.sources(language):
            continue

        def job(language=language):
            folder = run.workspace(design.folder, f"timing-{language}")
            passed, output = netlist(run, design, language, folder, memories=True)
            if not passed:
                return False, output
            gates = folder / "gates.json"
            script = f"read_rtlil {folder / 'design.il'}; synth_ice40 -top {design.top} -json {gates}"
            passed, output = run.tool(["yosys", "-q", "-p", script], folder)
            if not passed:
                return False, output
            # The seed is fixed because another placement gives another frequency.
            command = ["nextpnr-ice40", "--hx8k", "--package", "ct256", "--seed", "1"]
            command += ["--freq", str(design.clock), "--json", gates, "--report", folder / "report.json"]
            passed, output = run.tool(command, folder)
            found = re.findall(r"Max frequency for clock.*?: ([\d.]+) MHz", output)
            if not found:
                return False, output + "\nno clock frequency in the report"
            result = f"{found[-1]} MHz, goal {design.clock} MHz"
            missed = float(found[-1]) < design.clock
            return passed, result if passed or missed else output

        yield f"{design.label} {language}", job


def mutants(run, design):
    """Plant many small faults, and hold the test to the number it is known to miss."""
    if not design.mutants:
        return

    def job():
        folder = run.workspace(design.folder, "mutants")
        passed, output = run.tool([sys.executable, ROOT / "tools" / "mutants.py", run.folder, design.label, folder], folder, limit=LONG)
        counts = re.search(r"^\d+ mutants: \d+ found, (\d+) missed, .*$", output, re.MULTILINE)
        if not passed or not counts:
            return False, output
        wanted = design.mutants["missed"]
        if int(counts[1]) != wanted:
            return False, output + f"\nthe lab expects {wanted} missed"
        return True, counts[0]

    yield design.label, job


def judge(run, design):
    """Ask the solver about rules that somebody has proposed, and compare the counts with the lab's."""
    for number, entry in enumerate(design.judge):

        def job(number=number, entry=entry):
            folder = run.workspace(design.folder, f"judge-{number}")
            command = [sys.executable, ROOT / "tools" / "judge.py", run.folder, design.label, number, folder]
            passed, output = run.tool(command, folder)
            if not passed:
                return False, output
            line = output.strip().splitlines()[-1]
            if line.partition(": ")[2] != entry["result"]:
                return False, output + f"\nthe lab expects: {entry['result']}"
            return True, line

        yield design.label, job


def hashes(run):
    """The hash of every file the lab names."""
    names = {str((run.folder / "lab.toml").relative_to(ROOT))}
    for design in [*run.designs, *run.testbenches]:
        names.update(design.files())
    found = {}
    for name in sorted(names):
        path = ROOT / name
        found[name] = hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else "missing"
    return found


def record(run, files):
    """The files that passed, and the version of every tool the lab used."""
    tools = {}
    for name in sorted(run.used & set(VERSION)):
        output = subprocess.run(VERSION[name], capture_output=True, text=True)
        found = re.search(r"\d+(\.\d+)+", output.stdout + output.stderr)
        tools[name] = found.group() if found else "unknown"
    if any(testbench.uvm for testbench in run.testbenches):
        tools["uvm"] = uvm.COMMIT[:7]
    for name in {name for testbench in run.testbenches for name in getattr(testbench, "libraries", ())}:
        tools[name] = vhdl_library.LIBRARIES[name].release
    return {
        "files": files,
        "tools": tools,
        "date": datetime.date.today().isoformat(),
    }


def main():
    parser = argparse.ArgumentParser(description="Run a lab through its checks.")
    parser.add_argument("lab", help="a lab's name in labs/, or the path of its folder")
    parser.add_argument("--fast", action="store_true", help="leave out equiv, proof, timing, mutants, judge and UVM")
    parser.add_argument("--stage", choices=STAGES, help="run one stage only")
    options = parser.parse_args()

    folder = ROOT / "labs" / options.lab
    if not folder.is_dir():
        folder = Path(options.lab).resolve()
    try:
        run = Lab(folder)
    except (OSError, ValueError, TypeError) as problem:
        print(f"cannot read the lab: {problem}")
        return 2

    stages = [options.stage] if options.stage else [s for s in STAGES if not (options.fast and s in SLOW)]
    benches = [testbench for testbench in run.testbenches if not (options.fast and testbench.uvm)]
    failed, results = 0, []
    # Hashed before the first stage, so the record names the files the tools read.
    before = hashes(run)
    for design in run.designs:
        for top, passed, output in convert(run, design):
            print(f"{'pass' if passed else 'FAIL'}  convert {design.label} {top}", flush=True)
            if not passed:
                print(tail(output))
                (folder / "passed.json").unlink(missing_ok=True)
                return 1
    with ThreadPoolExecutor(max_workers=4) as pool:
        waiting = [
            (stage, label, pool.submit(job))
            for stage in stages
            for design in (benches if stage == "bench" else run.designs)
            for label, job in globals()[stage](run, design)
        ]
        for stage, label, future in waiting:
            passed, detail = future.result()
            first = detail.splitlines()[0] if passed and stage != "lint" else ""
            result = f"{stage:<6} {label}" + (f": {first}" if first else "")
            print(f"{'pass' if passed else 'FAIL'}  {result}", flush=True)
            results.append(result)
            if not passed:
                print(tail(detail))
                failed += 1

    after = hashes(run)
    for name in before:
        if after[name] != before[name]:
            print(f"FAIL  changed during the run: {name}")
            failed += 1

    passed_file = folder / "passed.json"
    if failed:
        passed_file.unlink(missing_ok=True)
        print(f"{failed} failed; the logs are in {run.build.relative_to(ROOT)}/")
        return 1
    if stages == STAGES:
        passed_file.write_text(json.dumps(record(run, before), indent=2) + "\n")
        # The lines of the run, for the report that tools/signoff.py makes.
        (run.build / "results.json").write_text(json.dumps({"files": before, "results": results}, indent=2) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
