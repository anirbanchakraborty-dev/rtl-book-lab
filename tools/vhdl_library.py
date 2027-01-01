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

# The components of UVVM that the labs use. Each is a VHDL library and names its files in its own compile_order.txt.
UVVM = "uvvm_util uvvm_vvc_framework bitvis_vip_scoreboard bitvis_vip_axistream"


@dataclass(frozen=True)
class Library:
    """One release of a library, held to a commit and a checksum."""

    source: str  # the repository on GitHub
    release: str
    commit: str
    sha256: str
    files: tuple = ()  # for a release that is one VHDL library
    components: tuple = ()  # for a release of several VHDL libraries, in the order in which they are compiled
    nvc: tuple = ()  # what a program that uses the library needs besides the search path
    ghdl: tuple = ()

    @property
    def folder(self):
        return ROOT / "build" / f"{self.source.split('/')[1].lower()}-{self.commit[:12]}"

    @property
    def url(self):
        return f"https://codeload.github.com/{self.source}/tar.gz/{self.commit}"

    def parts(self, name):
        """Each VHDL library of the release with its source files. Call it after the release is fetched."""
        sources = self.folder / "src"
        if self.files:
            return [(name, [sources / file for file in self.files])]
        found = []
        for component in self.components:
            script = sources / component / "script"
            lines = (script / "compile_order.txt").read_text().split("\n")
            files = [(script / line.strip()).resolve() for line in lines if line.strip().endswith(".vhd")]
            found.append((component, files))
        return found


LIBRARIES = {
    "osvvm": Library(
        source="OSVVM/OSVVM",
        release="2026.09",
        commit="716d751566b4fb6479f69c38cc01790744c911b7",
        sha256="7b67f79ee497caeacc1439c729d64ef16352a24ef72b13045f6d3336bd646c9d",
        files=tuple(f"{name}.vhd" for name in OSVVM.split()),
    ),
    "uvvm": Library(
        source="UVVM/UVVM",
        release="2026.12.17",
        commit="65748148aec26ac28ca72d8bb078201e0050935f",
        sha256="778517ff6fb4133299a1ce1b7705e7bf653112762b43fbdb636ee544aa94f540",
        components=tuple(UVVM.split()),
        nvc=("-H", "1g"),  # its queues need more memory than NVC takes by itself
        ghdl=("-frelaxed", "-Wno-hide", "-Wno-shared"),  # it has shared variables of ordinary types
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
        output = ""
        for part, sources in library.parts(name):
            if simulator == "nvc":
                options = ["--std=2008", f"--work={part}:{place / part}", "-L", place]
                command = ["nvc", *options, "-a", "--relaxed", *sources]
            else:
                options = ["-Wno-hide", "-Wno-shared", f"--work={part}", f"--workdir={place}", f"-P{place}"]
                command = ["ghdl", "-a", "--std=08", "-frelaxed", *options, *sources]
            passed, more = run.tool(command, folder, cwd=place)
            output += more
            if not passed:
                break
        if passed:
            (place / "ready").touch()
        return passed, output


def options(name, simulator):
    """The options with which a simulator finds the compiled library and runs a program that uses it."""
    library = LIBRARIES[name]
    place = library.folder / simulator
    return ["-L", str(place), *library.nvc] if simulator == "nvc" else [f"-P{place}", *library.ghdl]
