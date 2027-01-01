"""Plant many small faults in a design, and count how many its test finds.

    uv run tools/mutants.py labs/<slug> <design> <folder>

Yosys makes the faults, which are called mutants. Each one changes a single bit
at an input or an output of one cell of the netlist. All of them are built into
one simulation, and the number given with +mutant switches one on. A solver
then compares every mutant that the test misses with the good design, because
some changes make no difference that a user of the design could see.
"""

import json
import re
import subprocess
import sys
from dataclasses import dataclass, field
from pathlib import Path

import lab

ROOT = Path(__file__).resolve().parent.parent
LIMIT = 600  # seconds before a tool is given up on
CHANGE = {
    "inv": "inverted",
    "const0": "stuck at 0",
    "const1": "stuck at 1",
    "cnot0": "inverted while bit {ctrlbit} is 0",
    "cnot1": "inverted while bit {ctrlbit} is 1",
}
CELL = {
    "procmux": "choice",
    "ternary": "choice",
    "mem": "memory",
    "procdff": "register",
    "add": "addition",
    "sub": "subtraction",
    "eq": "comparison",
    "ne": "comparison",
    "and": "AND",
    "logic_and": "AND",
    "or": "OR",
    "logic_or": "OR",
    "not": "NOT",
    "logic_not": "NOT",
}


@dataclass
class Mutant:
    number: int
    options: str  # what Yosys's command `mutate` needs to plant it
    source: str  # the line of the design, as file:line
    found_by: list[str] = field(default_factory=list)
    differs: bool = True  # the solver's answer, asked only for a mutant that no test found

    @property
    def name(self):
        part = dict(re.findall(r"-(\w+) (\S+)", self.options))
        kind = part["cell"].split("$")[-2] if "$" in part["cell"] else part["cell"]
        side = "output" if part["port"][-1] in "YQ" else f"input {part['port'][-1]}"
        change = CHANGE[part["mode"]].format_map(part)
        return f"{side} bit {part['portbit']} of the {CELL.get(kind, kind)} {change}"


def yosys(script, folder):
    done = subprocess.run(["yosys", "-q", "-p", script], cwd=folder, capture_output=True, text=True, timeout=LIMIT)
    if done.returncode:
        raise RuntimeError(done.stdout + done.stderr)


def in_verilog(design, folder):
    """Have GHDL write a design in VHDL as Verilog, in which Yosys can plant its faults."""
    options = [design.standard("ghdl"), f"--workdir={folder}"]
    sources = [str(ROOT / name) for name in design.vhdl]
    subprocess.run(["ghdl", "-a", *options, *sources], cwd=folder, check=True)
    with open(folder / "from_vhdl.v", "w") as verilog:
        command = ["ghdl", "synth", "--no-formal", *options, "--out=verilog", design.top]
        subprocess.run(command, cwd=folder, stdout=verilog, stderr=subprocess.DEVNULL, check=True)
    return folder / "from_vhdl.v"


# listing:plant
def plant(files, top, number, seed, folder):
    """Choose the mutants, and write a Verilog file that holds all of them."""
    sources = " ".join(str(ROOT / name) for name in files)
    yosys(
        f"read_verilog -sv {sources}; prep -top {top} -flatten; write_rtlil good.il; "
        f"mutate -list {number} -seed {seed} -o list.txt",
        folder,
    )
    mutants = []
    for line in (folder / "list.txt").read_text().splitlines():
        if re.search(r"-port .?(RD_EN|RD_ARST|RD_SRST)\b", line):
            continue  # the read port of this memory has no enable and no reset
        options, _, places = line.removeprefix("mutate ").partition(" -src ")
        mutants.append(Mutant(len(mutants) + 1, options, source_line(options, places)))
    script = ["read_rtlil good.il"]
    script += [f"mutate -ctrl mutant 16 {mutant.number} {mutant.options}" for mutant in mutants]
    script += ["write_verilog -noattr all.v"]
    (folder / "plant.ys").write_text("\n".join(script) + "\n")
    yosys("script plant.ys", folder)
    return mutants
    # end:plant


def source_line(options, places):
    """The name of most cells holds their line. A register or a choice has it first in the list of places."""
    found = re.search(r"\$(/[^$]+:\d+)\$", options) or re.match(r"(.*?:\d+)\.", places)
    return found[1] if found else "?:0"


def with_switch(verilog):
    """Turn the input `mutant` into a register that the simulation sets from its command line."""
    verilog, ports = re.subn(r"^(module .*?), mutant\);", r"\1);", verilog, count=1, flags=re.MULTILINE)
    verilog, inputs = re.subn(r"^  input \[15:0\] mutant;\n", "", verilog, flags=re.MULTILINE)
    switch = '  reg [15:0] mutant;\n  initial if (!$value$plusargs("mutant=%d", mutant)) mutant = 0;\n'
    verilog, wires = re.subn(r"^  wire \[15:0\] mutant;\n", lambda _: switch, verilog, flags=re.MULTILINE)
    if (ports, inputs, wires) != (1, 1, 1):
        raise RuntimeError("Yosys wrote the input `mutant` in a form this program doesn't know")
    return verilog


def simulate(job):
    """Build the mutants once, and run the test for each number. Number 0 is the good design."""
    from cocotb_tools.runner import get_runner

    folder, test = Path(job["folder"]), ROOT / job["test"]
    sys.path.insert(0, str(test.parent))
    runner = get_runner("verilator")
    runner.build(
        sources=[folder / "switched.v"],
        hdl_toplevel=job["top"],
        build_dir=folder / "sim",
        build_args=["-Wno-fatal", "-Wno-lint", "--x-initial", "unique"],
        timescale=("1ns", "1ps"),
        log_file=folder / "build.txt",
    )
    found = {}
    for number in range(job["mutants"] + 1):
        results = folder / "sim" / "results.xml"
        results.unlink(missing_ok=True)
        try:
            runner.test(
                hdl_toplevel=job["top"],
                test_module=test.stem,
                build_dir=folder / "sim",
                results_xml=str(results),
                seed=7,
                plusargs=[f"+mutant={number}", "+verilator+rand+reset+2", "+verilator+seed+7"],
                log_file=folder / "sim" / f"{number}.txt",
            )
        except (SystemExit, RuntimeError):
            pass  # a run that ends early leaves no results, and failed_tests() counts it as found
        found[number] = lab.failed_tests(results)
    (folder / "found.json").write_text(json.dumps(found))


# listing:differ
def differs(mutant, top, same, folder):
    """Try to prove that the mutant behaves as the good design does. A failed proof is a real fault."""
    here = folder / f"same-{mutant.number}"
    here.mkdir(exist_ok=True)
    yosys(f"read_rtlil ../good.il; mutate {mutant.options}; rename {top} mutated; write_rtlil mutated.il", here)
    script = ["read_rtlil good.il", "read_rtlil mutated.il", f"read -formal {Path(same).name}"]
    script += [f"prep -top {Path(same).stem}"]
    task = ["[options]", "mode prove", "[engines]", "abc pdr", "[script]", *script]
    task += ["[files]", str(folder / "good.il"), str(here / "mutated.il"), str(ROOT / same)]
    (here / "same.sby").write_text("\n".join(task) + "\n")
    done = subprocess.run(["sby", "-f", "same.sby"], cwd=here, capture_output=True, text=True, timeout=LIMIT)
    answer = re.search(r"DONE \((PASS|FAIL)", done.stdout)
    if not answer:
        raise RuntimeError(done.stdout[-2000:])
    return answer[1] == "FAIL"
    # end:differ


def measure(files, top, test, number, seed, same, folder):
    """All mutants, with the tests that found each and the solver's answer for the others."""
    mutants = plant(files, top, number, seed, folder)
    (folder / "switched.v").write_text(with_switch((folder / "all.v").read_text()))
    job = {"folder": str(folder), "top": top, "test": test, "mutants": len(mutants)}
    (folder / "found.json").unlink(missing_ok=True)
    command = [sys.executable, __file__, "--simulate", json.dumps(job)]
    done = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
    if not (folder / "found.json").exists():
        raise RuntimeError(done.stdout[-1000:] + done.stderr[-1000:])
    found = json.loads((folder / "found.json").read_text())
    if found["0"]:
        raise RuntimeError(f"the test fails for the good design: {', '.join(found['0'])}")
    for mutant in mutants:
        mutant.found_by = found[str(mutant.number)]
        if not mutant.found_by:
            mutant.differs = differs(mutant, top, same, folder)
    return mutants


def report(mutants):
    """The counts, and every mutant that the test should have found, under the line it is in."""
    found = [m for m in mutants if m.found_by]
    missed = [m for m in mutants if not m.found_by and m.differs]
    harmless = len(mutants) - len(found) - len(missed)
    lines = [f"{len(mutants)} mutants: {len(found)} found, {len(missed)} missed, {harmless} without effect"]
    for source in sorted({m.source for m in missed}, key=lambda s: int(s.rsplit(":", 1)[1])):
        file, line = source.rsplit(":", 1)
        text = Path(file).read_text().splitlines()[int(line) - 1].strip() if Path(file).is_file() else ""
        lines.append(f"{Path(file).name}:{line}  {text}")
        lines += [f"    {m.number:>3}  {m.name}" for m in missed if m.source == source]
    return lines


def main(lab_folder, label, folder):
    """One design of a lab. The folder gets the netlists, the runs and the proofs."""
    design = next(d for d in lab.load(lab_folder)[0] if d.label == label)
    folder.mkdir(parents=True, exist_ok=True)
    plan, files = design.mutants, design.sv
    if plan.get("language") == "vhdl":
        files = [in_verilog(design, folder)]
    mutants = measure(files, design.top, design.test, plan["number"], plan["seed"], plan["same"], folder)
    print(*report(mutants), sep="\n")


if __name__ == "__main__":
    if sys.argv[1] == "--simulate":
        simulate(json.loads(sys.argv[2]))
    else:
        main(Path(sys.argv[1]), sys.argv[2], Path(sys.argv[3]).resolve())
