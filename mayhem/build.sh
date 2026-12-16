#!/usr/bin/env bash
#
# mayhem/build.sh — build the Surge fuzz harnesses (sanitized, JUCE-free engine) and upstream's own
# Catch2 unit-test runner (normal flags) for mayhem/test.sh. Runs in /mayhem as `mayhem`; offline-safe:
# every dependency is a git submodule already in the tree (CI checks out submodules recursively) or an
# apt package installed by mayhem/Dockerfile.
set -euo pipefail

[ -n "${SOURCE_DATE_EPOCH:-}" ] || unset SOURCE_DATE_EPOCH
: "${SANITIZER_FLAGS=-fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer}"
: "${DEBUG_FLAGS:=-g -gdwarf-3}"
: "${CC:=clang}" ; : "${CXX:=clang++}" ; : "${LIB_FUZZING_ENGINE:=-fsanitize=fuzzer}"
: "${STANDALONE_FUZZ_MAIN:=/opt/mayhem/StandaloneFuzzTargetMain.c}"
: "${MAYHEM_JOBS:=$(nproc)}"
: "${COVERAGE_FLAGS=}"
export SANITIZER_FLAGS DEBUG_FLAGS CC CXX LIB_FUZZING_ENGINE STANDALONE_FUZZ_MAIN MAYHEM_JOBS COVERAGE_FLAGS

cd "$SRC"

# Common upstream options: PUC Lua built in-tree (formula modulator + wavetable scripts stay enabled),
# no LTO, no CLAP/VST3/standalone wrappers.
COMMON_OPTS=(-GNinja -DENABLE_LTO=OFF -DSURGE_LUA_IMPL=puc -DSURGE_BUILD_CLAP=OFF
             -DSURGE_SKIP_STANDALONE=ON -DSURGE_SKIP_VST3=ON -DSURGE_SKIP_ALSA=ON)

# 1) Fuzz build: the JUCE-free engine (surge-common and its bundled libs) compiled with the sanitizers,
#    SanCov (-fsanitize=fuzzer-no-link, so the engine itself is coverage-instrumented) and DWARF 3.
#    The harness directory is injected after upstream's project() call (mayhem/fuzz/inject.cmake).
# LeakSanitizer is turned off at build time by linking mayhem/lsan_off.cc into every harness.
LSAN_OFF="$SRC/mayhem/lsan_off.cc"
FUZZ_FLAGS="$SANITIZER_FLAGS -fsanitize=fuzzer-no-link $DEBUG_FLAGS"
cmake -S . -B mayhem/build-fuzz "${COMMON_OPTS[@]}" \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DSURGE_SKIP_JUCE_FOR_RACK=ON -DSURGE_SKIP_WERROR=ON \
  -DCMAKE_PROJECT_Surge_INCLUDE="$SRC/mayhem/fuzz/inject.cmake" -DMAYHEM_LSAN_OFF="$LSAN_OFF" \
  -DCMAKE_C_FLAGS="$FUZZ_FLAGS" -DCMAKE_CXX_FLAGS="$FUZZ_FLAGS" \
  -DCMAKE_C_FLAGS_RELWITHDEBINFO="-O1" -DCMAKE_CXX_FLAGS_RELWITHDEBINFO="-O1"
TARGETS=(patch wt wav tuning modpreset formula wtscript query)
ninja -C mayhem/build-fuzz -j"$MAYHEM_JOBS" \
  $(for t in "${TARGETS[@]}"; do echo "fuzz_$t fuzz_$t-standalone"; done)
for t in "${TARGETS[@]}"; do
  cp -f "mayhem/build-fuzz/mayhem-fuzz/fuzz_$t" "/mayhem/fuzz_$t"
  cp -f "mayhem/build-fuzz/mayhem-fuzz/fuzz_$t-standalone" "/mayhem/fuzz_$t-standalone"
done

# 2) Test build: upstream's own surge-testrunner (Catch2; needs juce_core/juce_audio_basics) with the
#    project's normal Release flags, for mayhem/test.sh.
cmake -S . -B mayhem/build-test "${COMMON_OPTS[@]}" -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_C_FLAGS="$COVERAGE_FLAGS" -DCMAKE_CXX_FLAGS="$COVERAGE_FLAGS"
ninja -C mayhem/build-test -j"$MAYHEM_JOBS" surge-testrunner
