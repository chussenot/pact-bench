#!/usr/bin/env bash
# worker.sh <bead> <run-dir> [attempt]: one headless agent on one bead, in the
# worktree run-arm.sh made for it. Same model, tools and budget rule in every arm.
# XB_SYNC=1 adds one step before the commit. An attempt above 1 is a rework: the
# branch did not land, and a new agent is told to bring it up to the mainline.
set -euo pipefail
K=$(cd "$(dirname "$0")" && pwd)
b=$1 OUT=$2 att=${3:-1}
t() { jq -r --arg b "$b" ".tasks[] | select(.id == \$b) | $1" "$K/tasks.json"; }
files=$(t '.files | join(" ")'); test=$(t .test); budget=$(t .budget_usd)
dependents=$(jq -r --arg b "$b" '[.tasks[] | select(.depends_on | index($b)) | .id] | join(", ")' "$K/tasks.json")
verify="$(jq -r .verify_common "$K/tasks.json") && cargo test -q -- --exact $test 2>&1 | grep -q '1 passed'"
handoff="No bead depends on yours."
structured=""
[[ " ${XB_STRUCTURED:-} " == *" $b "* ]] && structured=" --state \"<what is done>\" --evidence \"<what you ran and what it showed>\" --remaining \"<what is left, or nothing>\" --accept \"<how the next agent can check your work>\""
[[ -n $dependents ]] && handoff="Beads that depend on yours: $dependents. Before you exit, run: pact handoff $b --confidence high|medium|low --findings \"<the interface they will use, and anything you did not check>\"$structured"
sync=""
[[ ${XB_SYNC:-} == 1 ]] && sync="
3b. Before you commit, check whether the mainline moved while you worked: git log --oneline HEAD..xb-main. If it lists anything, run git merge xb-main, resolve any conflict so that both your work and what landed are kept, and run the verify command again; if it now fails because of something another bead changed, adapt your code to it. This merge of xb-main into your own branch is allowed; step 7 still forbids merging into xb-main."
prompt="You are w-$b, one agent of a small pact-coordinated fleet on pact-bench, a small Rust library. Your bead: $b.

Objective: $(t .objective)
Acceptance: $(t .acceptance)
The acceptance test must be named exactly: $test

Files you own (lease them; touch nothing else): $files
Verify (must pass before you commit): $verify

Protocol, in order:
0. pact msg thread bead:$b
1. pact lease acquire $files --note \"$b: <one line>\". On exit 2: the same command with --wait 20m. Never poll.
2. Do the task. Keep the change small; no new dependency. If you need a file you do not own, stop and say so in your reply.
3. Run the verify command until it passes.$sync
4. git add <your files> && git commit --trailer Pact-Agent=w-$b -m \"<conventional commit message>\" -- <your files>. No Co-Authored-By trailer, no mention of any AI model. Never --amend. Never commit .pact/ or .beads/. Do not run bd.
5. $handoff
6. pact lease release --all
7. Do not merge, push or switch branches. Reply with the commit hash, the verify result and what you did not check."
((att > 1)) && prompt="You are w-$b, one agent of a small pact-coordinated fleet on pact-bench, a small Rust library. Your bead: $b. This is attempt $att: an earlier agent committed work for this bead on this branch, and it did not land on the mainline (xb-main). Either the branch conflicts with what landed meanwhile, or the two do not pass verification together.

Objective of the bead: $(t .objective)
Acceptance: $(t .acceptance)
The acceptance test must be named exactly: $test

Files the bead owns (lease them): $files
Verify (must pass before you commit): $verify

Protocol, in order:
1. pact lease acquire $files --note \"$b: rework, attempt $att\". On exit 2: the same command with --wait 20m. Never poll.
2. git merge xb-main. Resolve any conflict so that both this bead's work and what landed are kept. Then make the verify command pass; if it fails because of something another bead changed, adapt this bead's code to it, inside the bead's files where you can.
3. Commit the merge and any fix: git commit --trailer Pact-Agent=w-$b (with -m \"<conventional commit message>\" for a fix). No Co-Authored-By trailer, no mention of any AI model. Never --amend. Never commit .pact/ or .beads/. Do not run bd.
4. pact lease release --all
5. Do not push, do not switch branches, do not merge into xb-main. Reply with the commit hash, the verify result and what you did not check."
cd "$OUT/wt/$b"
export PACT_AGENT=w-$b BEADS_ACTOR=w-$b PACT_ATTEMPT=$att PACT_MODEL=${XB_MODEL:-claude-sonnet-5-5}
exec timeout 30m claude -p --model "$PACT_MODEL" --permission-mode acceptEdits \
  --allowedTools "Bash Read Edit Write Grep Glob" --settings '{"includeCoAuthoredBy":false,"attribution":{"commit":"","pr":""}}' \
  --max-budget-usd "$budget" "$prompt"
