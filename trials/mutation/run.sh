#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
rm -rf build && mkdir build
cp counter.sv tb_weak.sv tb_strong.sv config.mcy test_sim.sh test_eq.sh build/
export HOME="$PWD/build"
export PYTHONDONTWRITEBYTECODE=1
cd build

mcy init >init.log 2>&1
mcy run -j4 >run.log 2>&1
line=$(grep -m1 -o 'RESULT .*' run.log)
echo "$line"
value() { echo "$line" | sed "s/.*$1=\([0-9]*\).*/\1/"; }
[ "$(value changed)" -gt 0 ]
[ "$(value gap)" -eq 0 ]
if [ "$(value weak)" -ge "$(value strong)" ]; then
  echo "the weak test was not rated below the strong one"
  exit 1
fi
echo "PASS: of $(value changed) mutants that change the counter, the weak test kills $(value weak) and the strong test $(value strong)"
