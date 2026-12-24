#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
here=$PWD
rm -rf build
mkdir -p build

# check <label> <expected text> <log>
check() {
  if ! grep -q -- "$2" "$3"; then
    echo "$1: expected '$2'"
    tail -20 "$3"
    exit 1
  fi
  echo "$1: $(grep -m1 -o -- "$2.*" "$3")"
}

cc -c -O1 -o build/sat.o sat.c
cc -shared -fPIC -o build/sat.so sat.c

for v in good bug; do
  sv=satadd.sv
  vhd=satadd.vhd
  want='PASS 65536'
  if [ "$v" = bug ]; then
    sv=satadd_bug.sv
    vhd=satadd_bug.vhd
    want='MISMATCH a=1 b=255 design=0 model=255'
  fi

  verilator --binary -j 0 -Wno-fatal --top-module tb --Mdir "build/vl_$v" \
    "$sv" tb.sv "$here/sat.c" > "build/vl_$v.build.log" 2>&1
  "./build/vl_$v/Vtb" > "build/vl_$v.log" 2>&1 || true
  check "verilator $v" "$want" "build/vl_$v.log"

  nvc --std=2008 --work="build/nvc_$v" -a "$vhd" tb.vhd -e tb -r --load=./build/sat.so \
    > "build/nvc_$v.log" 2>&1 || true
  check "nvc $v" "$want" "build/nvc_$v.log"

  mkdir -p "build/ghdl_$v"
  ghdl -a --std=08 --workdir="build/ghdl_$v" "$vhd" tb.vhd
  ghdl -e --std=08 --workdir="build/ghdl_$v" -Wl,build/sat.o -o "build/ghdl_$v/tb" tb
  "./build/ghdl_$v/tb" > "build/ghdl_$v.log" 2>&1 || true
  check "ghdl $v" "$want" "build/ghdl_$v.log"
done

# Icarus has no DPI: the import line must be refused.
if iverilog -g2012 -o build/iv.vvp satadd.sv tb.sv > build/iv.log 2>&1; then
  echo "iverilog accepted the DPI import; recheck this trial"
  exit 1
fi
check "iverilog" 'tb.sv:3:' build/iv.log

echo "one C model checked SV (Verilator) and VHDL (NVC, GHDL); planted wrap bug caught by all three; Icarus rejects DPI"
