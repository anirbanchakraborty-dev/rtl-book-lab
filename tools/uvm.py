"""UVM for the labs: fetch the pinned copy once, name what Verilator needs to build it, read its summary."""

import hashlib
import re
import shutil
import tarfile
import tempfile
import threading
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXTRAS = ROOT / "tools" / "uvm-extras"

# Verilator's copy of Accellera's UVM library for IEEE 1800.2, held to one commit.
COMMIT = "656f20d087370a7c742e00188d20bbf30fa95339"
SHA256 = "fd28a1b0a789376dd83c3903f4f06cc38d4e5969f64062bea36da8e88c0c07b8"
URL = f"https://codeload.github.com/verilator/uvm/tar.gz/{COMMIT}"
SOURCE = ROOT / "build" / f"uvm-{COMMIT}" / "src"

fetching = threading.Lock()


def fetch(run, folder):
    """Put UVM into build/ unless it is there already. Returns (passed, output)."""
    with fetching:
        if (SOURCE / "uvm_pkg.sv").is_file():
            return True, ""
        archive = folder / "uvm.tar.gz"
        passed, output = run.tool(["curl", "-sSfL", "-o", archive, URL], folder)
        if not passed:
            return False, output + "\nUVM could not be fetched"
        found = hashlib.sha256(archive.read_bytes()).hexdigest()
        if found != SHA256:
            return False, f"UVM's archive has the checksum {found}, not {SHA256}"
        # Unpacked beside its place and moved there whole, so that half a copy is never taken for UVM.
        with tempfile.TemporaryDirectory(dir=ROOT / "build") as place:
            with tarfile.open(archive) as pack:
                pack.extractall(place, filter="data")
            shutil.rmtree(SOURCE.parent, ignore_errors=True)
            (Path(place) / SOURCE.parent.name).rename(SOURCE.parent)
        archive.unlink()
        return True, ""


def build_options():
    """What the Verilator command needs before the lab's own files."""
    # -O0 because the C++ compiler would spend longer on speed than the short programs of the labs win back.
    c_options = f"-O0 -Wno-deprecated-declarations -idirafter {EXTRAS}"
    options = ["-j", "6", "-CFLAGS", c_options, "--vpi", f"+incdir+{SOURCE}"]
    return [*options, SOURCE / "dpi" / "uvm_dpi.cc", SOURCE / "uvm_pkg.sv"]


def verdict(output):
    """What UVM's summary says: (passed, one line). The program's exit code is 0 even after a fatal error."""
    counts = [re.search(rf"^UVM_{kind} :\s*(\d+)", output, re.MULTILINE) for kind in ("ERROR", "FATAL")]
    if not all(counts):
        return False, "the program ended without UVM's summary"
    errors, fatals = (int(count.group(1)) for count in counts)
    return errors == fatals == 0, f"{errors} errors, {fatals} fatal"
