"""What a lab is, what a simulation reported, and one simulation run.

Run as a program, this file performs a single simulation described by the JSON
in its first argument. run.py starts one such process per simulator, so that no
two of them share a Python path or a build folder.
"""

import json
import sys
import tomllib
import xml.etree.ElementTree as ET
from dataclasses import dataclass, field
from pathlib import Path

import vhdl_library

ROOT = Path(__file__).resolve().parent.parent
STANDARDS = ("2008", "2019")
LANGUAGE = {"verilator": "sv", "icarus": "sv", "nvc": "vhdl", "ghdl": "vhdl"}
GATE_CELLS = ("generic", "ice40")  # Yosys's own gates, and the cells of an iCE40 FPGA
MEASURES = ("verilator", "nvc")  # the simulators that record code coverage


@dataclass
class Design:
    top: str
    name: str = ""  # what the runner calls the design, the top when empty
    sv: list[str] = field(default_factory=list)
    vhdl: list[str] = field(default_factory=list)
    vhdl_standard: str = "2008"
    test: str = ""
    bugs: list[dict] = field(default_factory=list)
    simulators: list[str] = field(default_factory=lambda: list(LANGUAGE))
    synthesis: bool = True
    # Run the test again on the gates Yosys makes: true, or a list of cell sets from GATE_CELLS.
    gates: bool | list = False
    equivalence: bool = False
    proof: list[str] = field(default_factory=list)
    block_rams: int = 0  # how many block RAMs the memories must fill on an iCE40, 0 for no check
    clock: float = 0  # the goal in MHz for the timing stage, 0 for none
    mutants: dict = field(default_factory=dict)  # number, seed, same (the comparison) and missed (how many)
    judge: list[dict] = field(default_factory=list)  # proposals (a file), and sv or mutants and seed
    waivers: list[dict] = field(default_factory=list)
    data: list[str] = field(default_factory=list)
    coverage: dict = field(default_factory=dict)  # for each simulator, the goal in percent for each kind
    parameters: dict = field(default_factory=dict)  # one setting; load() makes a design of each
    converted: list[dict] = field(default_factory=list)  # VHDL designs inside the SystemVerilog one
    made: list[str] = field(default_factory=list)  # the Verilog files the runner made of them

    @property
    def label(self):
        return " ".join([self.name or self.top, *setting(self.parameters)])

    @property
    def folder(self):
        return self.label.replace("=", "").replace(" ", "-")

    def waived(self):
        """Verilator's options for the warnings this design is allowed."""
        return [f"-Wno-{waiver['check']}" for waiver in self.waivers]

    def standard(self, tool):
        """The option that chooses the VHDL standard. NVC takes four digits, GHDL two."""
        return "--std=" + (self.vhdl_standard if tool == "nvc" else self.vhdl_standard[2:])

    def __post_init__(self):
        if self.vhdl_standard not in STANDARDS:
            raise ValueError(f"{self.top}: no VHDL standard {self.vhdl_standard}, only {' and '.join(STANDARDS)}")
        unknown = set(self.simulators) - set(LANGUAGE)
        if unknown:
            raise ValueError(f"{self.top}: unknown simulator {', '.join(sorted(unknown))}")
        for waiver in self.waivers:
            if not waiver.get("check") or not waiver.get("reason"):
                raise ValueError(f"{self.top}: a waiver needs a check and a reason")
        for cells in self.cell_sets:
            if cells not in GATE_CELLS:
                raise ValueError(f"{self.top}: unknown gate cells {cells}, expected one of {', '.join(GATE_CELLS)}")
        for bug in self.bugs:
            if bug.get("language") not in ("sv", "vhdl") or not bug.get("files"):
                raise ValueError(f"{self.top}: a bug needs a language and its files")
            if bug.get("found", "gates") != "gates":
                raise ValueError(f"{self.top}: a bug is found in the simulation, or found = \"gates\"")
            if "found" in bug and not self.cell_sets:
                raise ValueError(f"{self.top}: a bug found in the gates needs gates = true")
            if "cells" in bug and bug["cells"] not in self.cell_sets:
                raise ValueError(f"{self.top}: a bug names cells that `gates` doesn't list: {bug['cells']}")
            if not self.simulators_for(bug["language"]):
                raise ValueError(f"{self.top}: no simulator runs the {bug['language']} bug")
            wrong = set(bug.get("simulators", [])) - set(self.simulators_for(bug["language"]))
            if wrong:
                names = ", ".join(sorted(wrong))
                raise ValueError(f"{self.top}: {names} does not run the {bug['language']} bug")
        for simulator in self.coverage:
            if simulator not in MEASURES:
                raise ValueError(f"{self.top}: {simulator} measures no coverage")

    def sources(self, language):
        return [*self.sv, *self.made] if language == "sv" else self.vhdl

    def with_bug(self, entry):
        return [*entry["files"], *(self.made if entry["language"] == "sv" else [])]

    def bug_name(self, entry):
        """The faulty file, which is the first one that the design itself doesn't use."""
        own = {*self.sv, *self.vhdl}
        return Path(next((f for f in entry["files"] if f not in own), entry["files"][0])).name

    def simulators_for(self, language):
        return [s for s in self.simulators if LANGUAGE[s] == language and self.sources(language)]

    @property
    def cell_sets(self):
        """The cells the gates stage builds the design from."""
        if isinstance(self.gates, list):
            return tuple(self.gates)
        return ("generic",) if self.gates else ()

    def simulators_for_bug(self, bug):
        return [s for s in self.simulators_for(bug["language"]) if s in bug.get("simulators", [s])]

    def files(self):
        names = [*self.sv, *self.vhdl, *self.proof, *self.data]
        names += [self.test] if self.test else []
        names += [self.mutants["same"]] if self.mutants else []
        names += [name for entry in self.judge for name in (entry["proposals"], *entry.get("sv", []))]
        names += [name for bug in self.bugs for name in bug["files"]]
        names += [name for entry in self.converted for name in entry["vhdl"]]
        for proof in self.proof:
            folder = (ROOT / proof).parent
            for name in sby_files(ROOT / proof):
                names.append(str((folder / name).resolve().relative_to(ROOT)))
        return sorted(set(names))


@dataclass
class Testbench:
    """A testbench written in SystemVerilog, which Verilator turns into a program of its own."""

    top: str
    tb: list = field(default_factory=list)
    sv: list = field(default_factory=list)
    bugs: list = field(default_factory=list)
    waivers: list = field(default_factory=list)
    data: list = field(default_factory=list)
    c: list = field(default_factory=list)
    link: list = field(default_factory=list)
    coverage: bool = False
    points: bool = False  # count how often each line and signal edge of the design was reached
    uvm: list = field(default_factory=list)  # the names of its UVM tests, if it is one

    def __post_init__(self):
        if not self.tb:
            raise ValueError(f"{self.top}: the testbench names no file of its own")
        if not all(bug.get("files") for bug in self.bugs):
            raise ValueError(f"{self.top}: a bug needs its files")
        if not all(waiver.get("check") and waiver.get("reason") for waiver in self.waivers):
            raise ValueError(f"{self.top}: a waiver needs a check and a reason")

    @property
    def label(self):
        return self.top

    def waived(self):
        return [f"-Wno-{waiver['check']}" for waiver in self.waivers]

    def bug_name(self, entry):
        """The faulty file, which is the first one that the design itself doesn't use."""
        return Path(next((f for f in entry["files"] if f not in self.sv), entry["files"][0])).name

    def files(self):
        return sorted({*self.tb, *self.sv, *self.c, *self.data, *(name for bug in self.bugs for name in bug["files"])})


@dataclass
class VhdlBench:
    """A testbench written in VHDL, run in each of its simulators. It must report the word pass."""

    top: str
    vhdl: list = field(default_factory=list)  # in the order of analysis
    simulators: list = field(default_factory=lambda: ["nvc", "ghdl"])
    vhdl_standard: str = "2008"
    libraries: list = field(default_factory=list)  # of tools/vhdl_library.py, such as osvvm
    bugs: list = field(default_factory=list)
    data: list = field(default_factory=list)
    c: list = field(default_factory=list)
    link: list = field(default_factory=list)

    uvm = ()  # it has no UVM tests

    def __post_init__(self):
        if not self.vhdl:
            raise ValueError(f"{self.top}: the testbench names no file of its own")
        if self.vhdl_standard not in STANDARDS:
            raise ValueError(f"{self.top}: no VHDL standard {self.vhdl_standard}, only {' and '.join(STANDARDS)}")
        if unknown := set(self.libraries) - set(vhdl_library.LIBRARIES):
            raise ValueError(f"{self.top}: no library {', '.join(sorted(unknown))}")
        if not self.simulators or set(self.simulators) - {"nvc", "ghdl"}:
            raise ValueError(f"{self.top}: a testbench in VHDL runs in nvc, in ghdl or in both")
        if not all(bug.get("files") for bug in self.bugs):
            raise ValueError(f"{self.top}: a bug needs its files")

    def standard(self, tool):
        return "--std=" + (self.vhdl_standard if tool == "nvc" else self.vhdl_standard[2:])

    @property
    def label(self):
        return self.top

    def bug_name(self, entry):
        return Path(next((f for f in entry["files"] if f not in self.vhdl), entry["files"][0])).name

    def files(self):
        return sorted({*self.vhdl, *self.c, *self.data, *(name for bug in self.bugs for name in bug["files"])})


def sby_files(path):
    """The source files named in the [files] section of a .sby file."""
    inside = False
    names = []
    for line in path.read_text().splitlines():
        line = line.strip()
        if line.startswith("["):
            inside = line == "[files]"
        elif inside and line and not line.startswith("#"):
            names.append(line.split()[-1])
    return names


def setting(parameters):
    return [f"{name}={value}" for name, value in parameters.items()]


def each_setting(entry):
    """One design for every setting in a [[design]] table's parameters, or the design alone.

    A bug goes to the setting it names, or to the first. A proof goes to the first
    alone, because its .sby file chooses its own parameters.
    """
    settings = entry.pop("parameters", None)
    if not settings:
        return [Design(**entry)]
    bugs = []
    for bug in entry.pop("bugs", []):
        wanted = bug.get("parameters", settings[0])
        if wanted not in settings:
            raise ValueError(f"{entry['top']}: no setting {' '.join(setting(wanted))} for the bug")
        bugs.append((wanted, bug))
    proof = entry.pop("proof", [])
    return [
        Design(
            **entry,
            parameters=chosen,
            bugs=[bug for wanted, bug in bugs if wanted == chosen],
            proof=proof if chosen == settings[0] else [],
        )
        for chosen in settings
    ]


def load(folder):
    """Every design and every testbench in a lab folder's lab.toml, with each file they name present."""
    table = tomllib.loads((folder / "lab.toml").read_text())
    designs = [design for entry in table.get("design", []) for design in each_setting(entry)]
    testbenches = [Testbench(**entry) for entry in table.get("testbench", [])]
    testbenches += [VhdlBench(**entry) for entry in table.get("vhdl_bench", [])]
    if not designs and not testbenches:
        raise ValueError("lab.toml holds no [[design]] and no [[testbench]]")
    labels = [item.label for item in [*designs, *testbenches]]
    for label in labels:
        if labels.count(label) > 1:
            raise ValueError(f"two designs are named {label}")
    for design in [*designs, *testbenches]:
        for name in design.files():
            if not (ROOT / name).is_file():
                raise ValueError(f"{design.top}: {name} does not exist")
    return designs, testbenches


@dataclass
class Results:
    ran: int = 0
    passed: int = 0
    failed: int = 0
    assertion_failures: int = 0


def read_results(path):
    """Counts from a cocotb results file; a missing or unreadable file ran nothing."""
    results = Results()
    try:
        cases = list(ET.parse(path).iter("testcase"))
    except (OSError, ET.ParseError):
        return results
    for case in cases:
        if case.find("skipped") is not None:
            continue
        results.ran += 1
        problems = case.findall("failure") + case.findall("error")
        if not problems:
            results.passed += 1
            continue
        results.failed += 1
        if any(p.get("type") == "AssertionError" for p in problems):
            results.assertion_failures += 1
    return results


def failed_tests(path):
    """The names of the tests that failed. A run without results failed as a whole."""
    if not path.exists():
        return ["(no result)"]
    cases = ET.parse(path).getroot().iter("testcase")
    return [case.get("name") for case in cases if case.find("failure") is not None or case.find("error") is not None]


def simulate(job):
    """Build and run one design under one simulator, writing results.xml."""
    from cocotb_tools.runner import get_runner

    build = Path(job["build"])
    test = ROOT / job["test"]
    sys.path.insert(0, str(test.parent))
    settings = {
        # A register nothing has set starts at a random value, as a real one does.
        "verilator": {"timescale": ("1ns", "1ps"), "build_args": ["--x-initial", "unique"]},
        "icarus": {"timescale": ("1ns", "1ps")},
        "nvc": {"build_args": [job["standard"]]},
        "ghdl": {"build_args": [job["standard"]]},
    }[job["simulator"]]
    if job["simulator"] == "verilator":
        settings["build_args"] += job["waived"]
    if job["simulator"] == "verilator" and not job["warnings_stop"]:
        # A planted bug may also earn a warning. The question here is whether the test finds it.
        settings["build_args"].append("-Wno-fatal")
    if job["coverage"] and job["simulator"] == "verilator":
        settings["build_args"].append("--coverage")
    record = ["--cover=statement,branch,expression,toggle", f"--cover-file={build / 'coverage.ncdb'}"]
    runner = get_runner(job["simulator"])
    runner.build(
        sources=[ROOT / name for name in job["files"]],
        hdl_toplevel=job["top"],
        build_dir=build,
        always=True,
        parameters=job["parameters"],
        **settings,
    )
    (build / "built").touch()
    # The seed is fixed, so that a failure can be run again.
    start = ["+verilator+rand+reset+2", "+verilator+seed+7"]
    if job["coverage"]:
        # A random start would count as a change of the bits it sets, and no test caused it.
        start = ["+verilator+rand+reset+0"]
    runner.test(
        plusargs=start if job["simulator"] == "verilator" else [],
        seed=7,  # the random numbers of Python
        hdl_toplevel=job["top"],
        test_module=test.stem,
        build_dir=build,
        test_dir=build,
        results_xml=str(build / "results.xml"),
        **({"test_args": [job["standard"]]} if job["simulator"] == "ghdl" else {}),
        **({"elab_args": record} if job["simulator"] == "nvc" and job["coverage"] else {}),
        **({"timescale": ("1ns", "1ps")} if "timescale" in settings else {}),
    )


if __name__ == "__main__":
    simulate(json.loads(sys.argv[1]))
