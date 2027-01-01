"""VHDL libraries for the labs: fetch a pinned copy once, and compile it once for each simulator."""

import hashlib
import shutil
import tarfile
import tempfile
import threading
from collections import defaultdict
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# The files of OSVVM's script osvvm.pro for VHDL-2008, in its order.
OSVVM = """
IfElsePkg OsvvmTypesPkg SetGetBoundedGenericPkg SetGetBoundedPkg_Instances OsvvmScriptSettingsPkg
OsvvmScriptSettingsPkg_default OsvvmSettingsPkg OsvvmSettingsPkg_default TextUtilPkg FileUtilPkg ResolutionPkg NamePkg
OsvvmGlobalPkg CoverageVendorApiPkg_default NameStorePkg TranscriptBasePkg deprecated/LanguageSupport2019Pkg_c
deprecated/FileLinePathPkg_c deprecated/AssertApiPkg_c AlertLogPkg IdFifoPtPkg TbUtilPkg MessageListPkg SortListPkg_int
RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg CoveragePtPkg DelayCoveragePkg ResizePkg
deprecated/DynamicVectorPkg_IntV_c deprecated/DynamicVectorPkg_slv_c ScoreboardGenericPkg ScoreboardPkg_IntV
ScoreboardPkg_slv ScoreboardPkg_int ScoreboardPkg_signed ScoreboardPkg_unsigned MemorySupportPkg MemoryGenericPkg
MemoryPkg TranscriptPkg ReportPkg deprecated/RandomPkg2019_c ClockResetPkg OsvvmContext
"""


@dataclass(frozen=True)
class Library:
    """One release of a library, held to a commit and a checksum."""

    source: str  # the repository on GitHub
    release: str
    commit: str
    sha256: str
    files: tuple

    @property
    def folder(self):
        return ROOT / "build" / f"{self.source.split('/')[1].lower()}-{self.commit[:12]}"

    @property
    def url(self):
        return f"https://codeload.github.com/{self.source}/tar.gz/{self.commit}"


LIBRARIES = {
    "osvvm": Library(
        source="OSVVM/OSVVM",
        release="2026.09",
        commit="716d751566b4fb6479f69c38cc01790744c911b7",
        sha256="7b67f79ee497caeacc1439c729d64ef16352a24ef72b13045f6d3336bd646c9d",
        files=tuple(f"{name}.vhd" for name in OSVVM.split()),
    ),
}

guards = defaultdict(threading.Lock)


def fetch(run, library, folder):
    """Put the library's sources into build/ unless they are there already. Returns (passed, output)."""
    with guards[library.source]:
        if (library.folder / "src").is_dir():
            return True, ""
        archive = folder / "library.tar.gz"
        passed, output = run.tool(["curl", "-sSfL", "-o", archive, library.url], folder)
        if not passed:
            return False, output + f"\n{library.source} could not be fetched"
        found = hashlib.sha256(archive.read_bytes()).hexdigest()
        if found != library.sha256:
            return False, f"the archive of {library.source} has the checksum {found}, not {library.sha256}"
        # Unpacked beside its place and moved there whole, so that half a copy is never taken for the library.
        library.folder.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=library.folder) as place:
            with tarfile.open(archive) as pack:
                pack.extractall(place, filter="data")
            next(Path(place).iterdir()).rename(library.folder / "src")
        archive.unlink()
        return True, ""


def provide(run, name, simulator, folder):
    """Make the library ready for one simulator. Returns (passed, output)."""
    library = LIBRARIES[name]
    passed, output = fetch(run, library, folder)
    if not passed:
        return False, output
    place = library.folder / simulator
    with guards[name, simulator]:
        if (place / "ready").is_file():
            return True, ""
        shutil.rmtree(place, ignore_errors=True)
        place.mkdir(parents=True)
        sources = [library.folder / "src" / file for file in library.files]
        if simulator == "nvc":
            command = ["nvc", "--std=2008", f"--work={name}:{place / name}", "-a", "--relaxed", *sources]
        else:
            quiet = ["-Wno-hide", "-Wno-shared"]
            command = ["ghdl", "-a", "--std=08", "-frelaxed", *quiet, f"--work={name}", f"--workdir={place}", *sources]
        passed, output = run.tool(command, folder, cwd=place)
        if passed:
            (place / "ready").touch()
        return passed, output


def search_path(name, simulator):
    """The option with which a simulator finds the compiled library."""
    place = LIBRARIES[name].folder / simulator
    return ["-L", str(place)] if simulator == "nvc" else [f"-P{place}"]
