"""Collect what is known about a finished design in one report.

    uv run tools/run.py <slug>         do the work
    uv run tools/signoff.py <slug>     say whether the design may be signed off

The file labs/<slug>/signoff.toml lists the questions. Each is answered by the
results of a lab's last full run, and only if that lab used the files of this design.
"""

import hashlib
import json
import re
import sys
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


# listing:fresh
def stale(record, delivered, root=ROOT):
    """The files of the design that the lab never saw, or saw in another version."""
    seen = record["files"]
    return [name for name in delivered if seen.get(name) != digest(root / name)]
# end:fresh


# listing:answer
def answer(question, results):
    """The results that answer a question, and the patterns that found none."""
    found, missing = [], []
    for pattern in question["needs"]:
        lines = [line for line in results if re.search(pattern, line)]
        found += lines
        if not lines:
            missing.append(pattern)
    return list(dict.fromkeys(found)), missing
# end:answer


def evidence(slug, delivered, root=ROOT):
    """The results of a lab's last full run, or the reason why they can't be used."""
    passed, results = root / "labs" / slug / "passed.json", root / "build" / slug / "results.json"
    if not passed.is_file() or not results.is_file():
        return [], f"{slug} has no full run without a failure"
    record, run = json.loads(passed.read_text()), json.loads(results.read_text())
    if run["files"] != record["files"]:
        return [], f"the results of {slug} belong to another run than its record"
    changed = stale(record, delivered, root)
    if changed:
        return [], f"{slug} was run on another version of {', '.join(changed)}"
    return run["results"], ""


# listing:report
def report(slug, root=ROOT):
    """The lines of the report, and whether every question has its answer."""
    plan = tomllib.loads((root / "labs" / slug / "signoff.toml").read_text())
    designs = tomllib.loads((root / "labs" / slug / "lab.toml").read_text())["design"]
    delivered = sorted({name for design in designs for name in (*design["sv"], *design["vhdl"])})
    lines, signed = [plan["title"], f"{len(delivered)} files", ""], True
    for question in plan["question"]:
        results, problem = evidence(question.get("lab", slug), delivered, root)
        found, missing = answer(question, results)
        ready = not problem and not missing
        signed = signed and ready
        lines.append(f"{'yes ' if ready else 'OPEN'}  {question['text']}")
        lines += [f"        {line}" for line in found]
        lines += [f"        {problem}"] if problem else [f"        no result for {name}" for name in missing]
    for item in plan.get("open", []):
        lines += ["", f"left open: {item['what']}", f"           {item['why']}"]
    lines += ["", "may be signed off" if signed else "may not be signed off"]
    return lines, signed
# end:report


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    lines, signed = report(sys.argv[1])
    print("\n".join(lines))
    return 0 if signed else 1


if __name__ == "__main__":
    sys.exit(main())
