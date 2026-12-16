#!/usr/bin/env bash
#
# mayhem/test.sh — RUN upstream's own Catch2 unit tests (surge-testrunner, built by mayhem/build.sh with
# normal flags) for the areas the fuzz targets cover: patch/wavetable I/O, tuning, patch-DB query,
# formula/Lua, wavetable scripts, MSEG and modulation. Counts come from Catch2's JUnit report.
set -uo pipefail
[ -n "${SOURCE_DATE_EPOCH:-}" ] || unset SOURCE_DATE_EPOCH
: "${MAYHEM_JOBS:=$(nproc)}"
cd "$SRC"

emit_ctrf() {
  local tool="$1" passed="$2" failed="$3" skipped="${4:-0}" pending="${5:-0}" other="${6:-0}"
  local tests=$(( passed + failed + skipped + pending + other ))
  cat > "${CTRF_REPORT:-$SRC/ctrf-report.json}" <<JSON
{
  "results": {
    "tool": { "name": "$tool" },
    "summary": {
      "tests": $tests,
      "passed": $passed,
      "failed": $failed,
      "pending": $pending,
      "skipped": $skipped,
      "other": $other
    }
  }
}
JSON
  printf 'CTRF {"results":{"tool":{"name":"%s"},"summary":{"tests":%d,"passed":%d,"failed":%d,"pending":%d,"skipped":%d,"other":%d}}}\n' \
    "$tool" "$tests" "$passed" "$failed" "$pending" "$skipped" "$other"
  [ "$failed" -eq 0 ]
}

RUNNER="$SRC/mayhem/build-test/src/surge-testrunner/surge-testrunner"
if [ ! -x "$RUNNER" ]; then
  echo "test.sh: $RUNNER missing — mayhem/build.sh did not build it" >&2
  emit_ctrf catch2 0 1
  exit 1
fi

# Surge writes a user-data directory under $HOME; keep it in a scratch dir.
WORK="$(mktemp -d "${TMPDIR:-/tmp}/surgetest.XXXXXX")"
export HOME="$WORK"
JUNIT="$WORK/junit.xml"
TAGS='[io],[tun],[query],[formula],[lua],[wts],[mseg],[mod]'
"$RUNNER" "$TAGS" --reporter "junit::out=$JUNIT" --reporter console::out=- 2>&1 | tail -n 20
rc=${PIPESTATUS[0]}

cases=0; failed=0; skipped=0
if [ -s "$JUNIT" ]; then
  cases=$(grep -c '<testcase ' "$JUNIT" || true)
  failed=$(awk '/<testcase /{inc=1; f=0} inc && /<(failure|error)/{f=1} /<\/testcase>|<testcase [^>]*\/>/{if(inc&&f)n++; inc=0} END{print n+0}' "$JUNIT")
  skipped=$(grep -c '<skipped' "$JUNIT" || true)
fi
if [ "$cases" -eq 0 ]; then
  echo "test.sh: no test cases reported (runner produced no JUnit report)" >&2
  emit_ctrf catch2 0 1
  exit 1
fi
if [ "$rc" -ne 0 ] && [ "$failed" -eq 0 ]; then failed=1; fi
passed=$(( cases - failed - skipped ))
[ "$passed" -ge 0 ] || passed=0
emit_ctrf catch2 "$passed" "$failed" "$skipped"
