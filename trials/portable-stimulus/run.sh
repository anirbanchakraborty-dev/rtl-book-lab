#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
here=$PWD
lab=$(cd ../.. && pwd)
mkdir -p build/gen

# The PSS front end needs this older set; newer Zuspec releases do not import with it.
# pssparser has no wheel for Python 3.14, so this environment uses 3.13.
if [ ! -x build/venv313/bin/python ]; then
  uv venv -q --python 3.13 build/venv313
fi
py=$here/build/venv313/bin/python
uv pip install -q --python "$py" --no-deps \
  pssparser==3.1.1 ciostream==0.0.1.post23931272192 debug-mgr==0.0.2.33235051378 \
  networkx==3.6.1 pyyaml==6.0.3 \
  zuspec-dataclasses==0.0.1.26546908902rc0 zuspec-fe-pss==0.1.0.26547036320rc0 \
  zuspec-ir-core==0.1.0 cocotb==2.1.0 find-libpython==0.5.1 \
  pytest==9.2.0 iniconfig==2.3.1 packaging==26.4 pluggy==1.7.0 pygments==2.21.1

fail() {
  echo "$1"
  tail -20 "$2"
  exit 1
}

"$py" -B scenario.py counter.pss 1 build/gen/steps.json > build/gen/scenario.log 2>&1 ||
  fail "legal scenario did not solve" build/gen/scenario.log

if "$py" -B scenario.py illegal.pss 1 build/gen/illegal.json > build/gen/illegal.log 2>&1; then
  fail "illegal scenario was accepted" build/gen/illegal.log
fi
grep -q 'RandomizationError: No solution found' build/gen/illegal.log ||
  fail "illegal scenario failed for another reason" build/gen/illegal.log
echo "illegal scenario: $(grep -o 'RandomizationError: .*' build/gen/illegal.log)"

# Record the known gap, and stop if a release ever closes it.
"$py" -B scenario.py ignored.pss 1 build/gen/ignored.json > build/gen/ignored.log 2>&1 ||
  fail "inline constraint is now rejected; recheck the trial" build/gen/ignored.log
"$py" -B -c 'import json,sys; sys.exit(json.load(open("build/gen/ignored.json"))[0][2] == 7)' ||
  fail "inline constraint is now honoured; recheck the trial" build/gen/ignored.log
echo "known gap: 'with { cycles == 7; }' was silently dropped"

export STEPS=$here/build/gen/steps.json
good=$("$py" -B check.py "$lab/tests/fixtures/good/counter.sv" build/good)
bad=$("$py" -B check.py "$lab/tests/fixtures/good/counter_bug.sv" build/bug)
echo "scenario on counter: good $good, planted design bug $bad"
[ "$good" = PASSED ]
[ "$bad" = 'CAUGHT AssertionError' ]

echo "PSS source (a subset) solved by zuspec drives the counter through cocotb; unsatisfiable scenario rejected; inline and parent constraints are silently ignored"
