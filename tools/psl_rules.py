"""Give the PSL rules of a VHDL design to Yosys.

ghdl synth writes each rule as registers and a line that calls $fatal, and Yosys does not know $fatal.
This writes an assertion there instead, under the name of the rule.

    python3 psl_rules.py <top> <file.vhd> ...    writes <top>.v into the current folder
"""

import re
import subprocess
import sys
from pathlib import Path


# listing:lines
def for_yosys(verilog):
    """Turn each rule into an assertion that fails there, and drop the lines about covers."""
    verilog = re.sub(r'\$fatal\(1, "assertion\(cover\) failure \w+"\);', ";", verilog)
    verilog = re.sub(r'\$fatal\(1, "assertion failure (\w+)"\);', r"\1 : assert (0);", verilog)
    if "$fatal" in verilog:
        raise ValueError("ghdl synth wrote a $fatal line in a form this tool does not know")
    return verilog
# end:lines


def main(top, *files):
    command = ["ghdl", "synth", "--std=08", "--out=verilog", *files, "-e", top]
    result = subprocess.run(command, capture_output=True, text=True)
    if result.returncode:
        sys.exit(result.stderr)
    Path(f"{top}.v").write_text(for_yosys(result.stdout))


if __name__ == "__main__":
    main(*sys.argv[1:])
