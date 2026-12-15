#!/usr/bin/env bash
# ref-worker.sh <bead> <run-dir> [attempt]: a scripted worker that applies the
# bead's reference solution (reference/<bead>.sh beside tasks.json). No model, no
# cost. It tests the harness end to end, rework and XB_SYNC included, on real
# code; its timings are not data. Under XB_SYNC, or on a rework, it merges the
# mainline first and, on a conflict, takes the mainline's files and applies the
# solution again: the reference scripts adapt to the tree they find.
set -euo pipefail
K=$(cd "$(dirname "$0")" && pwd)
b=$1 OUT=$2 att=${3:-1}
read -r -a files <<< "$(jq -r --arg b "$b" '.tasks[] | select(.id == $b) | .files | join(" ")' "$K/tasks.json")"
mins=$(jq -r --arg b "$b" '.tasks[] | select(.id == $b) | .est_min' "$K/tasks.json")
cd "$OUT/wt/$b"
export PACT_AGENT=w-$b PACT_ATTEMPT=$att PACT_MODEL=ref
pact lease acquire "${files[@]}" --note "$b: reference solution, attempt $att" --wait 20m >/dev/null
sync() {
  git merge -q --no-edit xb-main >/dev/null 2>&1 && return 0
  git checkout --theirs -- "${files[@]}" 2>/dev/null || true
}
((att > 1)) && sync
sh "$K/reference/$b.sh"
sleep "$(echo "$mins * ${XB_STUB_SCALE:-0.1} * 60" | bc -l)"
if [[ ${XB_SYNC:-} == 1 ]] && ((att == 1)) && [[ -n $(git log --oneline HEAD..xb-main) ]]; then
  git add -- "${files[@]}" && git commit -q --trailer "Pact-Agent=w-$b" -m "feat: $b" -- "${files[@]}"
  sync; sh "$K/reference/$b.sh"
fi
git add -A -- src   # a rework may have to repair a caller in another bead's file
git commit -q --trailer "Pact-Agent=w-$b" -m "feat: $b, attempt $att" || true
pact lease release --all >/dev/null
