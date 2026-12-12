#!/usr/bin/env bash
# test_all.sh — build the library, then build and run every case consumer,
# diffing each against its golden output in test/expected/.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "== building library =="
make --no-print-directory -C nimlib all

PASS=0
FAIL=0

run_case() {
  local case_dir="$1"
  local case_name
  case_name="$(basename "$case_dir")"

  make --no-print-directory -C "$case_dir" build >/dev/null

  for lang in c luajit ctypes; do
    local out
    out="$(make --no-print-directory -C "$case_dir" "run-${lang}")"
    local expected="$ROOT/test/expected/${case_name}.${lang}.txt"
    if printf '%s\n' "$out" | diff -u "$expected" - >/dev/null 2>&1; then
      echo "PASS  ${case_name}.${lang}"
      PASS=$((PASS + 1))
    else
      echo "FAIL  ${case_name}.${lang}"
      printf '%s\n' "$out" | diff -u "$expected" - || true
      FAIL=$((FAIL + 1))
    fi
  done
}

run_case "$ROOT/cases/01_basic"
run_case "$ROOT/cases/02_hashtable"
run_case "$ROOT/cases/02b_hashtable_ptr"

echo "-----------------------------"
echo "passed=$PASS failed=$FAIL"

[ "$FAIL" -eq 0 ]
