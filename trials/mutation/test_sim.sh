#!/usr/bin/env bash
# One mutant against one testbench. MCY runs this in tasks/<id>.
set -euo pipefail
bash "$SCRIPTS/create_mutated.sh" -o mutated.v
iverilog -g2012 -o sim "$PRJDIR/$1.sv" mutated.v
vvp -n sim >sim.out
if grep -q TB_PASS sim.out; then
  echo "1 PASS" >output.txt
elif grep -q TB_FAIL sim.out; then
  echo "1 FAIL" >output.txt
else
  echo "1 ERROR" >output.txt
fi
