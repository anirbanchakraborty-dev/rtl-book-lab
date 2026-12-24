#!/usr/bin/env bash
# UVVM 2025.11.28 (the release pinned by NVC 1.23.1) utility library on NVC and GHDL.
set -euo pipefail
cd "$(dirname "$0")"
here="$PWD"
lib="$here/build/lib"
src="$here/build/cache/UVVM-2025.11.28/uvvm_util/script"

fail() { echo "FAIL: $1"; exit 1; }
has() { grep -q "$2" "$1" || fail "$1 lacks '$2'"; }
lacks() { if grep -q "$2" "$1"; then fail "$1 has '$2'"; fi; }

# The first run downloads and compiles all of UVVM, under a minute.
if [ ! -f build/installed ]; then
  mkdir -p build/home
  HOME="$here/build/home" CACHE="$here/build/cache" NVC_INSTALL_DEST="$lib" \
    nvc --install uvvm --dest="$lib" > build/install.log 2>&1
  touch build/installed
fi

rm -rf build/ghdl build/run
mkdir -p build/ghdl
for f in $(grep -v '^#' "$src/compile_order.txt"); do
  ghdl -a --std=08 -frelaxed --work=uvvm_util --workdir=build/ghdl -Pbuild/ghdl "$src/$f" >> build/ghdl/lib.log 2>&1 ||
    fail "GHDL could not compile $f"
done

for n in counter counter_bug; do
  mkdir -p "build/run/$n/nvc" "build/run/$n/ghdl"

  cd "$here/build/run/$n/nvc"
  nvc --std=2008 -L "$lib" -a "$here/$n.vhd" "$here/tb.vhd" -e tb -r > sim.log 2>&1 || true

  cd "$here/build/run/$n/ghdl"
  ghdl -a --std=08 -frelaxed -P"$here/build/ghdl" "$here/$n.vhd" "$here/tb.vhd"
  ghdl -e --std=08 -frelaxed -P"$here/build/ghdl" tb
  ghdl -r --std=08 -frelaxed -P"$here/build/ghdl" tb > sim.log 2>&1 || true
  cd "$here"
done

for s in nvc ghdl; do
  good="build/run/counter/$s/sim.log"
  bad="build/run/counter_bug/$s/sim.log"
  has "$good" '>> Simulation SUCCESS'
  lacks "$good" 'Failed. Value was'
  has "$bad" "Failed. Value was.*'hold at zero'"
  has "$bad" '>> Simulation FAILED, with unexpected serious alert'
done

echo "UVVM: NVC and GHDL pass the good counter and report check_value failures on the planted bug"
