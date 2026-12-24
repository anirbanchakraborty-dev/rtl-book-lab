#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
here=$PWD
lab=$(cd ../.. && pwd)
py=$lab/.venv/bin/python
mkdir -p build/home build/gen

# Amaranth, with the Yosys build it was released against.
if [ ! -x build/venv/bin/python ]; then
  uv venv -q --python "$py" build/venv
fi
uv pip install -q --python build/venv/bin/python 'amaranth[builtin-yosys]==0.5.10' \
  'amaranth-yosys==0.71.0.0.post135'
export AMARANTH_USE_YOSYS=builtin
# The WASM Yosys caches under the home folder.

# scala-cli from its GitHub release, checked against the release digest.
if [ ! -x build/scala-cli ]; then
  curl -fsSL -o build/scala-cli.gz \
    https://github.com/VirtusLab/scala-cli/releases/download/v1.20.0/scala-cli-aarch64-apple-darwin.gz
  echo "6719daf5cc13d15eb61e8ffcf024e21618f18428a294d6fa33e0161f4d7eb342  build/scala-cli.gz" |
    shasum -a 256 -c - >/dev/null
  gunzip -f build/scala-cli.gz
  chmod +x build/scala-cli
fi

# firtool, the program that turns Chisel output into Verilog.
if [ ! -x build/firtool-1.162.0/bin/firtool ]; then
  curl -fsSL -o build/firtool.tar.gz \
    https://github.com/llvm/circt/releases/download/firtool-1.162.0/firrtl-bin-macos-arm64.tar.gz
  echo "2e980cb26a68eb0eac825e7e7e3f9d9db565f598a555e25265164997a4c149bb  build/firtool.tar.gz" |
    shasum -a 256 -c - >/dev/null
  tar -xzf build/firtool.tar.gz -C build
  rm build/firtool.tar.gz
fi
export CHISEL_FIRTOOL_PATH=$here/build/firtool-1.162.0/bin

java_home=$(java -XshowSettings:properties -version 2>&1 | awk -F'= ' '/ java.home =/ {print $2}')
export COURSIER_CACHE=$here/build/coursier
export SCALA_CLI_HOME=$here/build/scala-home
export JAVA_TOOL_OPTIONS="${JAVA_TOOL_OPTIONS:-} -Duser.home=$here/build/home"

# generate <name> <command...>
generate() {
  local name=$1
  shift
  if ! "$@" > "build/gen/$name.log" 2>&1; then
    echo "$name: generation failed"
    grep -v JAVA_TOOL_OPTIONS "build/gen/$name.log" | tail -20
    exit 1
  fi
}

# Plant the same bug in each source: count while the enable is low.
sed 's/m\.If(self\.en)/m.If(~self.en)/' counter_amaranth.py > build/gen/counter_amaranth_bug.py
sed 's/when(en)/when(!en)/' counter.scala > build/gen/counter_bug.scala
grep -q 'm\.If(~self\.en)' build/gen/counter_amaranth_bug.py
grep -q 'when(!en)' build/gen/counter_bug.scala

chisel() {
  HOME=$here/build/home ./build/scala-cli run "$1" --server=false --jvm system \
    --java-home "$java_home" --suppress-experimental-warning -- "$2"
}

generate amaranth env HOME="$here/build/home" build/venv/bin/python -B counter_amaranth.py build/gen/amaranth.v
generate amaranth_bug env HOME="$here/build/home" build/venv/bin/python -B build/gen/counter_amaranth_bug.py build/gen/amaranth_bug.v
generate chisel chisel counter.scala build/gen/chisel.sv
generate chisel_bug chisel build/gen/counter_bug.scala build/gen/chisel_bug.sv

for sim in icarus verilator; do
  for v in amaranth.v chisel.sv; do
    base=${v%.*}
    ext=${v##*.}
    good=$("$py" -B check.py "build/gen/$v" "build/$sim-$base" "$sim")
    bad=$("$py" -B check.py "build/gen/${base}_bug.$ext" "build/$sim-${base}_bug" "$sim")
    echo "$sim $base: good $good, planted bug $bad"
    [ "$good" = PASSED ]
    [ "$bad" = 'CAUGHT AssertionError' ]
  done
done

echo "Amaranth 0.5.10 and Chisel 7.17.0 both emit Verilog that passes test_counter.py; the planted enable bug fails it on icarus and verilator"
