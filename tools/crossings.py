"""List the places in a design where a signal passes from one clock to another.

Yosys builds the design from gates and flip-flops. Every flip-flop is then followed
backwards, through the gates in front of it, to the flip-flops that feed it.

    uv run tools/crossings.py <lab>
"""

import json
import subprocess
import sys
import tempfile
import tomllib
from collections import defaultdict
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


@dataclass(frozen=True)
class Crossing:
    source: str
    target: str
    verdict: str


@dataclass
class FlipFlop:
    name: str
    clock: str
    inputs: dict  # the nets at D, at the enable and at the reset


def netlist(top, files):
    """The design as Yosys builds it, without any hierarchy left."""
    with tempfile.TemporaryDirectory() as folder:
        out = Path(folder) / "netlist.json"
        sources = " ".join(f'"{Path(f).resolve()}"' for f in files)
        script = f'read_verilog -sv {sources}; synth -flatten -top {top}; write_json "{out}"'
        done = subprocess.run(["yosys", "-q", "-p", script], capture_output=True, text=True)
        if done.returncode:
            raise SystemExit(done.stderr or done.stdout)
        return json.loads(out.read_text())["modules"][top]


def names(module):
    """One readable name for every net: the one that lies deepest in the hierarchy."""
    best = {}
    for name, net in module["netnames"].items():
        if net.get("hide_name"):
            continue
        offset = net.get("offset", 0)
        wide = len(net["bits"]) > 1
        for place, bit in enumerate(net["bits"]):
            label = f"{name}[{place + offset}]" if wide else name
            if bit not in best or label.count(".") < best[bit].count("."):
                best[bit] = label
    return best


def crossings(top, files):
    module = netlist(top, files)
    label = names(module)
    flops, drivers, readers = {}, {}, defaultdict(list)
    for cell in module["cells"].values():
        ends = {port: bits[0] for port, bits in cell["connections"].items() if bits}
        if "C" in ends and "Q" in ends:
            inputs = {port: bit for port, bit in ends.items() if port not in "CQ"}
            flops[ends["Q"]] = FlipFlop(label.get(ends["Q"], "?"), label[ends["C"]], inputs)
            for port, bit in inputs.items():
                readers[bit].append((port, ends["Q"]))
        elif "Y" in ends:
            drivers[ends["Y"]] = [bit for port, bit in ends.items() if port != "Y"]
            for port, bit in ends.items():
                if port != "Y":
                    readers[bit].append(("gate", None))
    for name, port in module["ports"].items():
        if port["direction"] == "output":
            for bit in port["bits"]:
                readers[bit].append(("output", None))

    # listing:trace
    def sources(net):
        """The flip-flops in front of a net, looking through all gates."""
        found, waiting, seen = set(), [net], set()
        while waiting:
            bit = waiting.pop()
            if bit in seen:
                continue
            seen.add(bit)
            if bit in flops:
                found.add(bit)
            else:
                waiting.extend(drivers.get(bit, []))
        return found

    def verdict(source, target):
        flop = flops[target]
        if any(net != source and source in sources(net) for net in flop.inputs.values()):
            return "through logic"
        for port, reader in readers[target]:
            if port != "D" or flops[reader].clock != flop.clock:
                return "single register"
        return "synchronized"

    result = set()
    for target, flop in flops.items():
        for net in flop.inputs.values():
            for source in sources(net):
                if flops[source].clock != flop.clock:
                    result.add(Crossing(flops[source].name, flop.name, verdict(source, target)))
    # end:trace

    for name, port in module["ports"].items():
        if port["direction"] != "output":
            continue
        for place, bit in enumerate(port["bits"]):
            behind = sources(bit)
            if len({flops[source].clock for source in behind}) > 1:
                end = f"{name}[{place}]" if len(port["bits"]) > 1 else name
                result |= {Crossing(flops[source].name, end, "two clocks at an output") for source in behind}
    return sorted(result, key=lambda c: (c.verdict, c.target, c.source))


def main():
    lab = tomllib.loads((ROOT / "labs" / sys.argv[1] / "lab.toml").read_text())
    for design in lab["design"]:
        if not design.get("synthesis", True):
            continue
        print(design.get("name", design["top"]))
        groups = defaultdict(list)
        for crossing in crossings(design["top"], [ROOT / f for f in design["sv"]]):
            groups[crossing.verdict].append(crossing)
        for verdict, found in groups.items():
            print(f"  {verdict}: {len(found)}")
            pairs = dict.fromkeys((c.source.split("[")[0], c.target.split("[")[0]) for c in found)
            for source, target in pairs:
                print(f"    {source} -> {target}")


if __name__ == "__main__":
    main()
