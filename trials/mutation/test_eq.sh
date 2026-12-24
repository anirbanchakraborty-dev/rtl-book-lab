#!/usr/bin/env bash
# Is the mutant provably the same circuit as the original? PASS means yes.
# clk2fflogic keeps clock mutants from looking equal: equiv_* ignores clocks.
set -euo pipefail
bash "$SCRIPTS/create_mutated.sh" -o mutated.il
if yosys -ql eq.log -p "read_rtlil ../../database/design.il; rename counter gold; clk2fflogic; read_rtlil mutated.il; rename counter gate; clk2fflogic gate; equiv_make gold gate equiv; hierarchy -top equiv; equiv_simple -undef; equiv_induct -undef; equiv_status -assert" >/dev/null 2>&1; then
  echo "1 PASS" >output.txt
elif grep -Eq 'Found [0-9]+ unproven' eq.log; then
  echo "1 FAIL" >output.txt
else
  echo "1 ERROR" >output.txt
fi
