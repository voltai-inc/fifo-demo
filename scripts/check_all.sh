#!/usr/bin/env bash
# Instructor check: run every bench in the course and confirm each still gives
# the verdicts the READMEs describe. Run it after a bitlevel upgrade or any
# edit to the course. About two minutes, most of it the step 4 exercise bench.
#
# The benches run in a temporary copy of the repository, so no results are
# left in the exercise folders for a trainee's session to find.
set -uo pipefail
repo="$(cd "$(dirname "$0")/.." && pwd)"
command -v bitlevel-compile >/dev/null || { echo "bitlevel-compile is not on PATH" >&2; exit 1; }

fails=0
report() {  # ok|FAIL, what, detail
  printf '%-5s %-44s %s\n' "$1" "$2" "$3"
  [[ "$1" == ok ]] || fails=$((fails + 1))
}

# ---- copies that must stay in step ----------------------------------------
same() {  # file file
  if cmp -s "$repo/$1" "$repo/$2"; then report ok "$2" "same as $1"
  else report FAIL "$2" "differs from $1"; fi
}
same rtl/sync_fifo.sv 01_bringup/exercise/rtl/sync_fifo.sv
same rtl/sync_fifo.sv 01_bringup/solution/rtl/sync_fifo.sv
same 02_assertions/exercise/sync_fifo_checker.sv 03_bug_hunt/exercise/sync_fifo_checker.sv
same 02_assertions/exercise/sync_fifo_checker.sv 03_bug_hunt/solution/sync_fifo_checker.sv
same 02_assertions/exercise/sync_fifo_checker.sv 04_unbounded_proof/exercise/sync_fifo_checker.sv
# The step 3 design differs from rtl/ only by its bug (and its comments).
code_diff=$(diff <(grep -v '^ *//' "$repo/rtl/sync_fifo.sv") \
                 <(grep -v '^ *//' "$repo/03_bug_hunt/exercise/sync_fifo.sv") | grep -c '^[<>]')
if [[ "$code_diff" == 2 ]]; then report ok 03_bug_hunt/exercise/sync_fifo.sv "one code line differs from rtl/"
else report FAIL 03_bug_hunt/exercise/sync_fifo.sv "$code_diff changed code lines (want 2: the bug)"; fi

# ---- benches ----------------------------------------------------------------
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -R "$repo"/. "$work"/
find "$work" \( -name .bitlevel_cache -o -name out \) -prune -exec rm -rf {} +

# bench dir | project file | analyze flags | expected "Verdicts:" line | expected "--prove:" prefix
benches=(
  "01_bringup/solution/config_rtl/sync_fifo|project.bl|--timeout 60|Verdicts: COVERED 6|"
  "02_assertions/exercise|project.bl|--timeout 2m|Verdicts: PASS 5 · COVERED 1|"
  "03_bug_hunt/exercise|project.bl|--timeout 2m|Verdicts: FAIL 1 · PASS 4 · COVERED 1|"
  "03_bug_hunt/solution|project.bl|--timeout 2m|Verdicts: PASS 5 · COVERED 1|"
  "04_unbounded_proof/exercise|project.bl|--timeout 1m|Verdicts: PASS 3 · BOUNDED_PASS 2 · COVERED 1|"
  "04_unbounded_proof/solution|project.bl|--timeout 1m|Verdicts: PASS 10 · COVERED 1|"
  "04_unbounded_proof/solution/prove|project_prove.bl|--prove --kind-depth 1 --timeout 10m|Verdicts: PASS 10|--prove: COMPLETE"
)
for b in "${benches[@]}"; do
  IFS='|' read -r dir bl flags want want_prove <<< "$b"
  (
    cd "$work/$dir" || exit 1
    bitlevel-compile "$bl" > compile.log 2>&1 || exit 2
    # shellcheck disable=SC2086
    bitlevel-analyze .bitlevel_cache --results-dir out $flags > analyze.log 2>&1 || exit 3
  )
  rc=$?
  log="$work/$dir/analyze.log"
  got=$(grep -m1 '^Verdicts:' "$log" 2>/dev/null)
  if (( rc == 2 )); then report FAIL "$dir" "compile failed"; continue; fi
  if (( rc != 0 )); then report FAIL "$dir" "analyze failed (exit $rc)"; continue; fi
  ok=ok
  [[ "$got" == "$want" ]] || ok=FAIL
  if [[ -n "$want_prove" ]] && ! grep -q -- "^$want_prove" "$log"; then ok=FAIL; fi
  if [[ $ok == ok ]]; then report ok "$dir" "$got${want_prove:+ · $want_prove}"
  else report FAIL "$dir" "got: ${got:-<no verdicts>}; want: $want${want_prove:+ · $want_prove}"; fi
done

exit $(( fails > 0 ))
