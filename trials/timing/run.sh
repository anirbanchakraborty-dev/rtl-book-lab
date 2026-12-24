#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
rm -rf build && mkdir build
chipdb=/opt/homebrew/share/icestorm/chipdb/chipdb-8k.txt

# One width per run: synthesis, place and route, then the second timer.
measure() {
  local w=$1 d=build/w$1
  mkdir "$d"
  yosys -q -l "$d/yosys.log" -p "read_verilog -sv adder.sv; chparam -set W $w adder; synth_ice40 -top adder -json $d/adder.json"
  nextpnr-ice40 --hx8k --package ct256 --seed 1 --json "$d/adder.json" --asc "$d/adder.asc" >"$d/nextpnr.log" 2>&1
  icetime -d hx8k -C "$chipdb" -t -r "$d/icetime.rpt" "$d/adder.asc" >"$d/icetime.log" 2>&1
}

fmax() { sed -n 's/.*Max frequency for clock.*: \([0-9.]*\) MHz.*/\1/p' "build/w$1/nextpnr.log" | tail -n 1; }
delay() { sed -n 's/^Total path delay: \([0-9.]*\) ns.*/\1/p' "build/w$1/icetime.rpt"; }

measure 16
measure 32
for w in 16 32; do
  grep -q 'Critical path report for clock' "build/w$w/nextpnr.log"
  [ -n "$(fmax $w)" ] && [ -n "$(delay $w)" ]
  grep -q 'carryin -> carryout' "build/w$w/icetime.rpt"
  echo "W=$w nextpnr: $(fmax $w) MHz; icetime: $(delay $w) ns"
done
awk -v f16="$(fmax 16)" -v f32="$(fmax 32)" -v d16="$(delay 16)" -v d32="$(delay 32)" \
  'BEGIN { exit !(f32 < f16 && d32 > d16) }'
echo "PASS: 32-bit adder is slower than 16-bit: nextpnr $(fmax 16) -> $(fmax 32) MHz, icetime $(delay 16) -> $(delay 32) ns"
