#!/usr/bin/env bash
# UVM register model on Verilator 5.054: write, read back and mirror check.
set -euo pipefail
cd "$(dirname "$0")"

# verilator/uvm, Verilator's copy of Accellera UVM 1800.2-2020.3.1, pinned by commit.
commit=656f20d087370a7c742e00188d20bbf30fa95339
uvm="build/uvm-$commit/src"

fail() { echo "FAIL: $1"; exit 1; }
has() { grep -q "$2" "$1" || fail "$1 lacks '$2'"; }
lacks() { if grep -q "$2" "$1"; then fail "$1 has '$2'"; fi; }

mkdir -p build
if [ ! -f "$uvm/uvm_pkg.sv" ]; then
  curl -sSfL -o build/uvm.tar.gz "https://codeload.github.com/verilator/uvm/tar.gz/$commit"
  tar -xzf build/uvm.tar.gz -C build
fi

compile() {
  CCACHE_DISABLE=1 verilator --binary --timing -j 0 -Wno-fatal -Wno-lint -O1 -CFLAGS -O0 \
    +define+UVM_NO_DPI "+incdir+$uvm" "$uvm/uvm_pkg.sv" "$1.sv" tb.sv \
    --top-module top --Mdir "build/$1" -o simv > "build/$1.build.log" 2>&1
}

compile regfile &
good_pid=$!
compile regfile_bug &
bug_pid=$!
wait "$good_pid" || fail "good build failed, see build/regfile.build.log"
wait "$bug_pid" || fail "bug build failed, see build/regfile_bug.build.log"

build/regfile/simv > build/regfile.log 2>&1 || true
build/regfile_bug/simv > build/regfile_bug.log 2>&1 || true

has build/regfile.log 'ctrl wrote 0xa5 read 0xa5'
has build/regfile.log 'data wrote 0x3c read 0x3c'
has build/regfile.log 'UVM_ERROR :    0'
has build/regfile.log 'UVM_FATAL :    0'
lacks build/regfile.log 'does not match mirrored value'

has build/regfile_bug.log 'UVM_ERROR .*Register "regs.data" value read from DUT .* does not match mirrored value'
lacks build/regfile_bug.log 'Register "regs.ctrl" value read from DUT'

echo "UVM registers: Verilator passes the good register file and the mirror check reports the DATA bug"
