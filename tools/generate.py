"""Write the Verilog of the FIFO generators in hdl/chisel and hdl/amaranth, in several sizes.

The files are kept in the lab, so its tests need neither Chisel nor Amaranth. This tool needs the
network the first time. It fetches Scala CLI, which then fetches Chisel and its compiler, and uv
fetches Amaranth. Everything stays under build/.

  uv run tools/generate.py             write the files again
  uv run tools/generate.py --check     only say whether the files are what the generators write
"""

import filecmp
import gzip
import hashlib
import os
import platform
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HDL = ROOT / "hdl"
CACHE = ROOT / "build" / "generators"

# listing:targets
GOOD, FAULTY = HDL / "generated" / "hardware-generators", HDL / "bugs" / "hardware-generators"
TARGETS = [
    (HDL / "chisel" / "hardware-generators" / "Fifo.scala", GOOD, ["8x8", "6x8", "1x8"]),
    (HDL / "amaranth" / "hardware-generators" / "fifo.py", GOOD, ["8x8", "6x8", "1x8"]),
    (FAULTY / "Fifo.scala", FAULTY, ["8x8", "6x8"]),
    (FAULTY / "fifo.py", FAULTY, ["8x8", "6x8"]),
]
# end:targets

AMARANTH = ["amaranth==0.5.10", "amaranth-yosys==0.71.0.0.post135"]
SCALA_CLI = "1.20.0"
LAUNCHERS = {
    ("Darwin", "arm64"): (
        "scala-cli-aarch64-apple-darwin",
        "6719daf5cc13d15eb61e8ffcf024e21618f18428a294d6fa33e0161f4d7eb342",
    ),
    ("Linux", "x86_64"): (
        "scala-cli-x86_64-pc-linux",
        "851f337e64168fcb884d747ec44d45ced66b4426ce2b0a1b95c920118e197d29",
    ),
}


def scala_cli():
    """The path of Scala CLI, fetched the first time and compared with the checksum above."""
    if (platform.system(), platform.machine()) not in LAUNCHERS:
        sys.exit(f"no Scala CLI is named here for {platform.system()} on {platform.machine()}")
    name, checksum = LAUNCHERS[platform.system(), platform.machine()]
    path = CACHE / f"{name}-{SCALA_CLI}"
    if not path.exists():
        address = f"https://github.com/VirtusLab/scala-cli/releases/download/v{SCALA_CLI}/{name}.gz"
        with urllib.request.urlopen(address) as answer:
            data = answer.read()
        if hashlib.sha256(data).hexdigest() != checksum:
            sys.exit(f"{address} is not the file this tool expects")
        CACHE.mkdir(parents=True, exist_ok=True)
        path.write_bytes(gzip.decompress(data))
        path.chmod(0o755)
    return path


def generate(source, sizes, folder):
    """Run one generator in a copy of its folder, and return the Verilog files it writes."""
    shutil.copy(source, folder)
    environment = dict(os.environ, AMARANTH_USE_YOSYS="builtin")
    if source.suffix == ".py":
        packages = [word for package in AMARANTH for word in ("--with", package)]
        command = ["uv", "run", "--no-project", *packages, "python", source.name, *sizes]
    else:
        command = [scala_cli(), "run", "-q", "--server=false", "--workspace", folder, source.name, "--", *sizes]
        environment |= {
            "COURSIER_CACHE": str(CACHE / "coursier"),
            "COURSIER_ARCHIVE_CACHE": str(CACHE / "archives"),
            "SCALA_CLI_HOME": str(CACHE / "scala-cli"),
            "XDG_CACHE_HOME": str(CACHE / "cache"),
        }
    subprocess.run(command, cwd=folder, env=environment, check=True)
    files = sorted([*folder.glob("*.sv"), *folder.glob("*.v")])
    for file in files:
        file.write_text(tidy(file.read_text(), source))
    return files


def tidy(text, source):
    """Keep the source lines of the generator itself, without the folders of this computer."""
    text = re.sub(rf'\(\* src = "[^"]*/{re.escape(source.name)}:(\d+)" \*\)', rf"/* {source.name}:\1 */", text)
    text = re.sub(r'^ *\(\* src = "[^"]*" \*\)\n', "", text, flags=re.MULTILINE)
    return re.sub(r"[ \t]+$", "", text, flags=re.MULTILINE)


def main():
    check = "--check" in sys.argv[1:]
    stale = []
    for source, target, sizes in TARGETS:
        with tempfile.TemporaryDirectory() as folder:
            for file in generate(source, sizes, Path(folder).resolve()):
                kept = target / file.name
                if kept.exists() and filecmp.cmp(file, kept, shallow=False):
                    continue
                stale.append(str(kept.relative_to(ROOT)))
                if not check:
                    target.mkdir(parents=True, exist_ok=True)
                    shutil.copy(file, kept)
    for name in stale:
        print(f"{name} {'is not what its generator writes' if check else 'was written'}")
    if not stale:
        print("every file is what its generator writes")
    return bool(check and stale)


if __name__ == "__main__":
    sys.exit(main())
