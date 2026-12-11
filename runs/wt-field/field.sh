#!/usr/bin/env bash
# field.sh: the pact-02v.1 field run. One wave of six independent pact-bench
# beads, each spawned in its own worktree by `wt spawn`. pb-i01/03/05 land
# themselves with `wt land`; pb-i02/04/06 are landed by this orchestrator with
# `pact merge --verify` from the main checkout, then `wt remove`d.
set -uo pipefail
F=/home/chussenot/Documents/chussenot/pb-runs/wt-field
K=/home/chussenot/Documents/chussenot/pact-bench/harness
export PATH=$HOME/.local/share/mise/installs/github-chussenot-pact/0.23.0:$PATH
export PACT_AGENT=orch BEADS_ACTOR=orch
cd "$F/repo"
now() { date -u +%Y-%m-%dT%H:%M:%S.%3NZ; }
log() { jq -cn --arg at "$(now)" --arg e "$1" --arg b "${2:-}" --arg x "${3:-}" '{at:$at,event:$e,bead:$b,detail:$x}' >> "$F/field.jsonl"; }

[[ $(wt config approvals list --format=json | jq -r .state) == approved ]] || { echo "project hooks not approved" >&2; exit 1; }
pact --version | head -1

RUN=${RUN:-wt-field-2}; T0=$(date +%s)
pact context set run "$RUN"
pact context set topology-expectation worktrees
pact context set scheduler one-wave-all-at-once
pact context set commit-policy trailer
pact context set landing "wt-land: pb-i01 pb-i03 pb-i05; pact-merge: pb-i02 pb-i04 pb-i06"

WT_LAND=(pb-i01 pb-i03 pb-i05); PACT_MERGE=(pb-i02 pb-i04 pb-i06)
log start
for b in "${WT_LAND[@]}" "${PACT_MERGE[@]}"; do
  (
    log spawn "$b"
    timeout 30m wt spawn --agent="$b" --model=claude-sonnet-5-5 -- -p --model claude-sonnet-5-5 \
      --permission-mode acceptEdits --allowedTools Bash,Read,Edit,Write,Grep,Glob \
      --settings "$F/worker-settings.json" --max-budget-usd 1 --output-format json \
      < "$F/prompts/$b.md" > "$F/logs/$b.json" 2> "$F/logs/$b.err"
    code=$?; echo $code > "$F/logs/$b.exit"; log exited "$b" "$code"
  ) &
done

verify_of() {
  echo "$(jq -r .verify_common "$K/tasks.json") && cargo test -q -- --exact $(jq -r --arg b "$1" '.tasks[]|select(.id==$b)|.test' "$K/tasks.json") 2>&1 | grep -q '1 passed'"
}

left=("${PACT_MERGE[@]}"); left_unmerged=()
while ((${#left[@]})); do
  rest=()
  for b in "${left[@]}"; do
    if [[ -f $F/logs/$b.exit ]]; then
      if [[ -z $(git log --oneline "main..$b" 2>/dev/null) ]]; then
        log no-commit "$b"; left_unmerged+=("$b"); continue  # nothing to land: keep the worktree to look at
      fi
      log merge-start "$b"
      pact merge "$b" --verify "$(verify_of "$b")" > "$F/logs/$b.merge" 2>&1; m=$?
      log merge-end "$b" "$m"
      wt remove "$b" > "$F/logs/$b.remove" 2>&1; r=$?
      log removed "$b" "$r"
    else
      rest+=("$b")
    fi
  done
  left=("${rest[@]}")
  ((${#left[@]})) && sleep 2
done
wait
log end

{
  echo "## wt list"; wt list 2>&1
  echo "## leases"; pact lease ls 2>&1
  echo "## main"; git log --format='%h %s | %(trailers:key=Pact-Agent,valueonly,separator=%x2C)' main
  S="$(( $(date +%s) - T0 + 5 ))s"
  echo "## audit commit-correlation (since $S)"; pact audit --since "$S" --check commit-correlation 2>&1
  echo "## audit topology (since $S)"; pact audit --since "$S" --check topology --expect worktrees --allow-main orch 2>&1
  echo "## doctor"; pact doctor 2>&1
} > "$F/report.txt"
command cp -f .pact/events.jsonl .pact/messages.jsonl "$F/" 2>/dev/null
echo done
