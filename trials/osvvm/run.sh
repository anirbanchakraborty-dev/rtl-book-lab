#!/usr/bin/env bash
# OSVVM 2025.06a (the tag pinned by NVC 1.23.1) on NVC and GHDL.
set -euo pipefail
cd "$(dirname "$0")"
here="$PWD"
lib="$here/build/lib"
src="$here/build/cache/OsvvmLibraries-2025.06a"

fail() { echo "FAIL: $1"; exit 1; }
has() { grep -q "$2" "$1" || fail "$1 lacks '$2'"; }
lacks() { if grep -q "$2" "$1"; then fail "$1 has '$2'"; fi; }

# The first run downloads and compiles every OSVVM library, about 3 minutes.
if [ ! -f build/installed ]; then
  mkdir -p build/home
  HOME="$here/build/home" CACHE="$here/build/cache" NVC_INSTALL_DEST="$lib" \
    nvc --install osvvm --dest="$lib" > build/install.log 2>&1
  touch build/installed
fi

# GHDL compiles the core library only, in the order NVC's installer used.
rm -rf build/ghdl build/run
mkdir -p build/ghdl
files=$(grep -E -- '--work=osvvm:[^ ]*/OSVVM\.08 .* -a ' build/install.log | awk '{print $NF}' | sed 's/_NVC\.vhd$/_default.vhd/')
[ -n "$files" ] || fail "no file order in build/install.log"
for f in $files; do
  ghdl -a --std=08 --work=osvvm --workdir=build/ghdl -Pbuild/ghdl "$src/$f" >> build/ghdl/lib.log 2>&1 ||
    fail "GHDL could not compile $f"
done

for n in counter counter_bug; do
  mkdir -p "build/run/$n/nvc" "build/run/$n/ghdl"

  cd "$here/build/run/$n/nvc"
  nvc --std=2008 -L "$lib" -a "$here/$n.vhd" "$here/tb.vhd" -e tb -r > sim.log 2>&1 || true

  cd "$here/build/run/$n/ghdl"
  ghdl -a --std=08 -P"$here/build/ghdl" "$here/$n.vhd" "$here/tb.vhd"
  ghdl -e --std=08 -P"$here/build/ghdl" tb
  ghdl -r --std=08 -P"$here/build/ghdl" tb > sim.log 2>&1 || true
  cd "$here"
done

for s in nvc ghdl; do
  good="build/run/counter/$s/sim.log"
  bad="build/run/counter_bug/$s/sim.log"
  has "$good" 'DONE   PASSED   tb'
  lacks "$good" 'Alert'
  lacks "$good" 'coverage goal missed'
  has "$good" 'Bin:(3) .*AtLeast = 5'
  has "$bad" 'Alert  ERROR     in counter'
  has "$bad" 'DONE   FAILED   tb'
done

echo "OSVVM: NVC and GHDL pass the good counter with coverage met and alert on the planted bug"
