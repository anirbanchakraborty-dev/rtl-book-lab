"""Run pssc, the open tool for the Portable Stimulus standard, in an environment of its own.

pssc has no build for the Python of this lab on macOS, so uv gives it Python 3.12 under build/.

  uv run tools/pssc.py             write the SystemVerilog and the C of tb/portable-stimulus again
  uv run tools/pssc.py --check     only say whether the files there are what pssc writes
"""

import fcntl
import filecmp
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MODEL = ROOT / "tb" / "portable-stimulus"
VERSION = "0.8.0"
LOCK = MODEL / "pssc-requirements.txt"
ENVIRONMENT = ROOT / "build" / f"pssc-{VERSION}"

# listing:targets
TARGETS = {
    "generated/sv": "uart.pss --target sv-native --root-action uart_c::conversation_a",
    "generated/c": "uart.pss address_map.pss --target op-model-c --mem-access selectable --root uart_c",
}
# end:targets


def pssc():
    """The command of the installed tool. The first call installs it, and calls at the same time wait for that."""
    ready = ENVIRONMENT / "ready"
    ENVIRONMENT.parent.mkdir(exist_ok=True)
    with open(ENVIRONMENT.with_suffix(".lock"), "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if not ready.exists():
            python = ENVIRONMENT / "bin" / "python"
            subprocess.run(["uv", "venv", "-q", "--clear", "--python", "3.12", ENVIRONMENT], check=True)
            subprocess.run(["uv", "pip", "install", "-q", "--require-hashes", "--python", python, "-r", LOCK], check=True)
            ready.touch()
    return ENVIRONMENT / "bin" / "pssc"


def generate(folder):
    """Let pssc write the files of every target below `folder`."""
    for name, words in TARGETS.items():
        out = Path(folder) / name
        out.mkdir(parents=True, exist_ok=True)
        subprocess.run([pssc(), "compile", *words.split(), "-o", out], cwd=MODEL, check=True, stdout=subprocess.DEVNULL)


def differences():
    """The generated files in the lab that are not what pssc writes now."""
    with tempfile.TemporaryDirectory() as folder:
        generate(folder)
        found = []
        for name in TARGETS:
            new, kept = Path(folder) / name, MODEL / name
            files = {path.name for path in [*new.iterdir(), *(kept.iterdir() if kept.exists() else [])]}
            _, changed, missing = filecmp.cmpfiles(new, kept, files, shallow=False)
            found += [f"{name}/{file}" for file in sorted(changed + missing)]
        return found


if __name__ == "__main__":
    if "--check" not in sys.argv:
        generate(MODEL)
    found = differences()
    print("\n".join(["different:", *found]) if found else "the generated files are what pssc writes")
    sys.exit(1 if found else 0)
