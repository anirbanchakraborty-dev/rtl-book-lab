"""Judge rules that somebody has proposed for a design: are they true, and what do they find?

    uv run tools/judge.py labs/<slug> <design> <number of the entry> <folder>

The file of proposals holds one rule in a line, as `name: expression`. Each rule is
first read word by word, because text that a program has written is not to be
compiled unseen. Then a solver looks for a run that breaks it. The rules that hold for
all time are put beside a design with many small faults, and each one is counted by
the faults that it sees.
"""

import re
import subprocess
import sys
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import lab
import mutants

ROOT = Path(__file__).resolve().parent.parent
CYCLES = 4000
DEPTH = 20
PORTS = {"rst", "in_valid", "in_ready", "in_data", "out_valid", "out_ready", "out_data", "count"}

# listing:words
WORD = re.compile(r"\s*(\$?[A-Za-z_]\w*|\d*'s?[bdhBDH][0-9a-fA-F_]+|\d+'(?=\()|\d+|[()\[\]{}?:,~^&|!=<>+\-*%]+)")
FUNCTIONS = {"$past", "$stable", "$changed", "$rose", "$fell", "$countones", "$onehot", "$onehot0"}


def unknown_word(rule, ports):
    """The first word that is neither a port nor one of a few functions, operators and numbers."""
    place = 0
    rule = rule.rstrip()
    while place < len(rule):
        found = WORD.match(rule, place)
        if not found:
            return rule[place:].split()[0]
        word = found[1]
        if re.match(r"[$A-Za-z_]", word) and word not in ports and word not in FUNCTIONS:
            return word
        place = found.end()
    return None
# end:words


def proposals(text):
    """The rules in an answer, by name. Anything that is not `name: expression` is left out."""
    found = {}
    for line in text.splitlines():
        rule = re.match(r"[\s\-*`]*([A-Za-z_]\w*)`?\s*:\s*`?(.+?)[;`\s]*$", line)
        if rule:
            found[rule[1]] = rule[2]
    return found


PROOF = """
// listing:proof
module rule_proof (
  input logic clk, rst, in_valid, out_ready,
  input logic [7:0] in_data
);
  logic in_ready, out_valid;
  logic [7:0] out_data;
  logic [3:0] count;
  fifo dut (.*);

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;
  always_comb if (!started) assume (rst);

  always_ff @(posedge clk)
    if (started && !rst && !$past(rst)) proposed : assert (RULE);
endmodule
// end:proof
"""

SCRIPT = """[options]
mode {mode}
timeout 300
[engines]
{engine}
[script]
read -formal {files}
read -formal rule_proof.sv
prep -top rule_proof
memory_map
[files]
{sources}
rule_proof.sv
"""

BENCH = """
module judge_tb;
  logic clk = 1'b0, rst = 1'b1, in_valid = 1'b0, out_ready = 1'b0;
  logic [7:0] in_data = '0;
  logic in_ready, out_valid, good_ready, good_valid;
  logic [7:0] out_data, good_data;
  logic [3:0] count, good_count;
  logic running = 1'b0, differs = 1'b0;
  logic [RULES-1:0] broken = '0;
  int writing = 2, reading = 2;

  faulty dut (.*);
  fifo good (.in_ready(good_ready), .out_valid(good_valid), .out_data(good_data), .count(good_count), .*);

  always @(posedge clk) begin
    running <= !rst;
    if (!rst && (in_ready != good_ready || out_valid != good_valid || count != good_count
        || (good_valid && out_data != good_data))) differs <= 1'b1;
    if (!rst && running) begin
CHECKS
    end
  end

  initial begin
    for (int cycle = 0; cycle < CYCLES; cycle++) begin
      #5 clk = 1'b1;
      #5 clk = 1'b0;
      if (cycle % 32 == 0) begin
        writing = $urandom_range(4);
        reading = $urandom_range(4);
      end
      rst = cycle < 2 || $urandom_range(299) == 0;
      in_valid = $urandom_range(3) < writing;
      out_ready = $urandom_range(3) < reading;
      in_data = 8'($urandom);
    end
    $display("result %b %b", differs, broken);
    $finish;
  end
endmodule
"""


def prove(rule, sources, folder):
    """Look for a short counterexample first, then for a proof without a limit."""
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "rule_proof.sv").write_text(PROOF.replace("RULE", rule))
    files = " ".join(path.name for path in sources)
    for name, mode, engine in (("short", f"bmc\ndepth {DEPTH}", "smtbmc yices"), ("proof", "prove", "abc pdr")):
        text = SCRIPT.format(mode=mode, engine=engine, files=files, sources="\n".join(map(str, sources)))
        (folder / f"{name}.sby").write_text(text)
        done = subprocess.run(["sby", "-f", f"{name}.sby"], cwd=folder, capture_output=True, text=True, timeout=900)
        if "DONE (FAIL" in done.stdout:
            return "false"
        if "Does not work for combinational networks" in done.stdout:
            return "true"  # no register is left in the rule, so the short run has tried every case
        if "DONE (PASS" not in done.stdout:
            return "not read" if "ERROR" in done.stdout else "open"
    return "true"


def count_mutants(rules, design, number, seed, folder):
    """For each mutant: does it differ from the good design, and which rules does it break?"""
    mutants.plant(design.sv, design.top, number, seed, folder)
    switched = mutants.with_switch((folder / "all.v").read_text())
    (folder / "faulty.v").write_text(re.sub(r"^module fifo\b", "module faulty", switched, flags=re.M))
    checks = "\n".join(f"      if (!({rule})) broken[{n}] <= 1'b1;" for n, rule in enumerate(rules))
    bench = BENCH.replace("CHECKS", checks).replace("RULES", str(max(len(rules), 1))).replace("CYCLES", str(CYCLES))
    (folder / "judge_tb.sv").write_text(bench)
    command = ["verilator", "--binary", "--timing", "-Wno-lint", "-Wno-fatal", "--x-initial", "unique"]
    command += ["--timescale", "1ns/1ps", "--top", "judge_tb", "judge_tb.sv", "faulty.v"]
    command += [str(ROOT / name) for name in design.sv]
    done = subprocess.run(command, cwd=folder, capture_output=True, text=True, timeout=600)
    if done.returncode:
        sys.exit(done.stdout + done.stderr)
    found = {}
    for mutant in range(number + 1):
        run = [folder / "obj_dir" / "Vjudge_tb", f"+mutant={mutant}", "+verilator+rand+reset+2", "+verilator+seed+7"]
        text = subprocess.run(run, capture_output=True, text=True, timeout=60).stdout
        differs, broken = re.search(r"result (\d) (\d+)", text).groups()
        found[mutant] = (differs == "1", {n for n, bit in enumerate(reversed(broken)) if bit == "1"})
    if found[0] != (False, set()):
        sys.exit("the good design breaks a rule that was proved for it")
    return found


def main():
    folder = Path(sys.argv[4]).resolve()
    design = next(d for d in lab.load(ROOT / sys.argv[1])[0] if d.label == sys.argv[2])
    entry = design.judge[int(sys.argv[3])]
    answer = Path(entry["proposals"])
    sources = [ROOT / name for name in entry.get("sv", design.sv)]
    rules = proposals((ROOT / answer).read_text())

    verdicts = {}
    with ThreadPoolExecutor(2) as pool:
        jobs = {}
        for name, rule in rules.items():
            word = unknown_word(rule, PORTS)
            if word:
                verdicts[name] = f"refused, it uses {word}"
            else:
                jobs[name] = pool.submit(prove, rule, sources, folder / name)
        for name, job in jobs.items():
            verdicts[name] = job.result()

    true = [name for name in rules if verdicts[name] == "true"]
    seen = {}
    if entry.get("mutants"):
        seen = count_mutants([rules[name] for name in true], design, entry["mutants"], entry["seed"], folder)
    for name, rule in rules.items():
        verdict = verdicts[name]
        if seen and name in true:
            verdict += f", sees {sum(true.index(name) in broken for _, broken in seen.values())}"
        print(f"{verdict:12} {name}: {rule}")
    kinds = Counter(verdict.partition(",")[0] for verdict in verdicts.values())
    line = f"{answer.name}: {len(rules)} rules, " + ", ".join(
        f"{kinds[kind]} {kind}" for kind in ("refused", "not read", "false", "open", "true") if kinds[kind]
    )
    if seen:
        differing = sum(differs for differs, _ in seen.values())
        line += f", which see {sum(bool(broken) for _, broken in seen.values())} of {differing} mutants"
        unseen = [number for number, (differs, broken) in seen.items() if differs and not broken]
        (folder / "unseen.txt").write_text("\n".join(map(str, unseen)) + "\n")
    print(line)


if __name__ == "__main__":
    main()
