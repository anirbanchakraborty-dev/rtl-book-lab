#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
rm -rf build && mkdir build

prep='hierarchy -check -top dut; proc; flatten; check -assert; memory_map; opt_clean'

# Planted bugs: the type override is left out, and the inversion is left out.
sed 's/acc #(.T(logic \[11:0\])) u/acc u/' types.sv >build/types_bug.sv
sed 's/m.data  <= not s.data;/m.data  <= s.data;/' views.vhd >build/views_bug.vhd
if cmp -s types.sv build/types_bug.sv || cmp -s views.vhd build/views_bug.vhd; then
  echo "a planted bug was not planted"
  exit 1
fi

# SystemVerilog goes through sv2v first.
from_sv() {
  sv2v --top=dut "$1" >"build/$2.v"
  yosys -q -p "read_verilog build/$2.v; $prep; write_rtlil build/$2.il"
}

# VHDL-2019 goes through GHDL synthesis. GHDL names a record field s[valid],
# so those ports are renamed to the plain names before the comparison.
from_vhdl() {
  mkdir "build/$2.work"
  ghdl -a --std=19 --workdir="build/$2.work" "$1"
  ghdl synth --std=19 --workdir="build/$2.work" --out=verilog dut >"build/$2.v"
  local r="" p f
  if grep -q 's\[valid\]' "build/$2.v"; then
    r="select -module dut;"
    for p in s m; do
      for f in valid data ready; do r="$r rename $p[$f] ${p}_$f;"; done
    done
  fi
  yosys -q -p "read_verilog build/$2.v; $r select -clear; $prep; write_rtlil build/$2.il"
}

equal() {
  yosys -l "build/$1-vs-$2.log" -p "read_rtlil build/$1.il; rename dut gold; read_rtlil build/$2.il; rename dut gate; clk2fflogic; equiv_make gold gate equiv; hierarchy -top equiv; opt_clean; equiv_simple -undef; equiv_induct -undef; equiv_status -assert" >/dev/null 2>&1
}
must_differ() {
  if equal "$1" "$2"; then
    echo "bug not caught: $2"
    exit 1
  fi
  grep -E 'Found [0-9]+ unproven \$equiv cells' "build/$1-vs-$2.log"
}

# Yosys on its own does not read a type parameter.
if yosys -q -p 'read_verilog -sv types.sv' >build/direct.log 2>&1; then
  echo "note: Yosys now reads the type parameter"
else
  grep -m1 'syntax error' build/direct.log
fi

from_sv plain.sv sv_plain
from_sv types.sv sv_types
from_sv build/types_bug.sv sv_bug
from_vhdl plain.vhd vhd_plain
from_vhdl views.vhd vhd_views
from_vhdl build/views_bug.vhd vhd_bug

equal sv_plain sv_types
must_differ sv_plain sv_bug
equal vhd_plain vhd_views
must_differ vhd_plain vhd_bug
echo "PASS: type parameter (via sv2v) and mode view (via ghdl synth --std=19) both prove equal to plain code; both planted bugs fail the proof"
