#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
rm -rf build && mkdir build
export PYTHONDONTWRITEBYTECODE=1
python=../../.venv/bin/python
good=../../tests/fixtures/good
share=$(yosys-config --datdir)

for d in counter counter_bug; do
  yosys -q -p "read_verilog -sv $good/$d.sv; synth_ice40 -top counter; write_verilog -noattr build/$d-ice40.v"
  yosys -q -p "read_verilog -sv $good/$d.sv; synth -top counter; write_verilog -noattr -noexpr build/$d-generic.v"
done
grep -q 'SB_DFF' build/counter-ice40.v
grep -q '\$_' build/counter-generic.v

# run SIMULATOR FLOW DESIGN
run() {
  local out=build/$1-$2-$3 lib
  if [ "$2" = ice40 ]; then lib="$share/ice40/cells_sim.v"; else lib="$share/simcells.v $share/simlib.v"; fi
  # Verilator rejects the tran primitive in simlib.v, and gate netlists need only simcells.v.
  [ "$1-$2" = verilator-generic ] && lib="$share/simcells.v"
  mkdir "$out"
  # shellcheck disable=SC2086
  "$python" sim.py "$1" "$out" "build/$3-$2.v" $lib >"$out/log.txt" 2>&1 || true
}

for s in icarus verilator; do
  for f in ice40 generic; do
    run $s $f counter
    run $s $f counter_bug
    g=build/$s-$f-counter/log.txt
    b=build/$s-$f-counter_bug/log.txt
    grep -Eq 'TESTS=([0-9]+) PASS=\1 FAIL=0' "$g" || { echo "$s $f: good netlist did not pass"; tail -n 20 "$g"; exit 1; }
    grep -Eq 'TESTS=[0-9]+ PASS=[0-9]+ FAIL=[1-9]' "$b" || { echo "$s $f: bug not caught"; tail -n 20 "$b"; exit 1; }
    grep -m1 'AssertionError' "$b"
    echo "$s $f: good passes, bug caught"
  done
done
echo "PASS: one cocotb test runs on ice40 and generic netlists under Icarus and Verilator, and fails on the planted bug"
