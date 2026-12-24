#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
rm -rf build && mkdir -p build/sv-parent build/vhdl-parent build/translated

# Record what NVC does with both languages in one run, in each direction.
native() {
  local out=$1
  shift
  if nvc --std=2008 --work="work:$out/work" -a "$@" >"$out/log.txt" 2>&1; then
    echo "note: NVC now runs $out; this trial can be revisited"
    grep -m1 'counted 20 steps' "$out/log.txt" || true
  else
    grep -m1 -E '\*\* (Error|Fatal)' "$out/log.txt"
  fi
}
native build/sv-parent incr.vhd count4.sv tb.vhd -e tb -r
native build/vhdl-parent incr.sv count4.vhd tb.vhd -e tb -r

# The route that works: GHDL turns the VHDL into Verilog, Icarus runs the whole.
translated() {
  local name=$1 source=$2
  local d=build/translated/$name
  mkdir "$d"
  ghdl -a --std=08 --workdir="$d" "$source"
  ghdl synth --std=08 --workdir="$d" --out=verilog incr >"$d/incr.v"
  iverilog -g2012 -o "$d/sim.vvp" "$d/incr.v" count4.sv tb.sv
  vvp -N "$d/sim.vvp" >"$d/log.txt" 2>&1
}

# Planted bug: the VHDL part adds two.
sed 's/unsigned(a) + 1)/unsigned(a) + 2)/' incr.vhd >build/incr_bug.vhd
if cmp -s incr.vhd build/incr_bug.vhd; then
  echo "the bug was not planted"
  exit 1
fi

translated good incr.vhd
grep 'counted 20 steps correctly' build/translated/good/log.txt
if translated bug build/incr_bug.vhd; then
  echo "bug not caught"
  exit 1
fi
grep -m1 'count mismatch at step 1' build/translated/bug/log.txt
echo "PASS by translation, not native mixed-language: ghdl synth to Verilog then Icarus; the planted bug is caught"
