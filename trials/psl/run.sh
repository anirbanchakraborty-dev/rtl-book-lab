#!/usr/bin/env bash
# PSL assertions in VHDL comments: NVC and GHDL simulation, then an SBY proof on GHDL's netlist.
set -euo pipefail
cd "$(dirname "$0")"
here="$PWD"
rm -rf build

fail() { echo "FAIL: $1"; exit 1; }
has() { grep -q "$2" "$1" || fail "$1 lacks '$2'"; }
lacks() { if grep -q "$2" "$1"; then fail "$1 has '$2'"; fi; }

for n in counter counter_bug; do
  mkdir -p "build/$n"
  cd "$here/build/$n"

  nvc --std=2008 -a --psl "$here/$n.vhd" "$here/tb.vhd" -e --cover=functional tb -r > nvc.log 2>&1 || true
  has nvc.log "stimulus done"

  ghdl -a --std=08 -fpsl "$here/$n.vhd" "$here/tb.vhd"
  ghdl -e --std=08 -fpsl tb
  ghdl -r --std=08 -fpsl tb --psl-report=psl.json > ghdl.log 2>&1 || true
  has ghdl.log "stimulus done"

  # GHDL writes $fatal for an assertion, which Yosys rejects, so it is rewritten as assert(0).
  # The VHDL-style cover line is not Verilog and is dropped.
  ghdl synth --std=08 -fpsl --no-assert-cover --out=verilog "$here/$n.vhd" -e counter > synth.v
  sed -e '/severity note/d' -e 's/\$fatal(1, "assertion failure [a-z_]*");/assert (0);/' synth.v > proof.v
  grep -q 'assert (0);' proof.v || fail "no assertion reached the netlist"
  printf '[options]\nmode prove\ndepth 4\n[engines]\nsmtbmc yices\n[script]\nread -formal proof.v\nprep -top counter\n[files]\nproof.v\n' > proof.sby
  sby -f proof.sby > sby.log 2>&1 || true
  cd "$here"
done

lacks build/counter/nvc.log "PSL assertion failed"
lacks build/counter/ghdl.log "psl assertion error"
has build/counter/sby.log "DONE (PASS"
grep -q '"status": "covered"' build/counter/psl.json || fail "GHDL cover not reached"

has build/counter_bug/nvc.log "PSL assertion failed"
has build/counter_bug/ghdl.log "psl assertion error"
has build/counter_bug/sby.log "Assert failed in counter"
has build/counter_bug/sby.log "DONE (FAIL"

echo "PSL: NVC, GHDL and SBY (on GHDL's edited netlist) pass the good counter and catch the planted bug"
