# pact-bench

A fixed workload for pact's scheduling experiments (pact study §14, Phase 4; bead
`pact-2bn.6`). The library code is deliberately small. What matters is the shape
of the work:

| Class | Tasks | What it exercises |
|---|---|---|
| chain | `pb-c01` → `pb-c02` → `pb-c03` → `pb-c04` → `pb-c05` | a dependency chain of depth 5: tokenize, parse, eval, show, run |
| shared file | `pb-s01`, `pb-s02`, `pb-s03` | three tasks appending to `src/text.rs`: lease contention |
| independent | `pb-i01` … `pb-i07` | seven tasks with one file each |

The base commit (`harness/tasks.json` → `base_commit`, tag `workload-v2`)
declares every module and leaves each one empty, so a task touches only the
files its manifest entry lists. `src/text.rs` holds one slot line per
shared-file task, separated by unchanged lines, so git's three-way merge keeps
all three and the class measures lease contention rather than merge conflicts.
The first base, `02fc2a1`, used `merge=union` instead, which could interleave
two appended blocks into code that does not compile (field run `fleet-6di15`).

**Ids.** Each is `pb-` plus three characters, the shortest pact's bead-id
grammar accepts (`pb-c1` is not an id, and a ledger row naming it carries no
bead). **Neutral start.** The ids are chosen so the chain head sorts first. In
Experiment B, the baseline's tie-break by id therefore starts the chain head at
t = 0 like `pact plan next` does, and the arms differ only in what they choose
after each chain bead lands. With cap 2 and ten non-chain beads ready from the
start, that choice comes up four times per run. The Experiment B pilot on
NicoloBros never reached it (its independents finished before the chain head
landed), and its whole difference came from the t = 0 tie-break.

## Running

```sh
XB_OUT=~/xb-runs harness/run-arm.sh A <run-id>          # or B; --stub for a free dry run
XB_RECOUNT=recount harness/collect.sh ~/xb-runs/<run-id>  # friction.json, cost.tsv, measures.json
```

`run-arm.sh` clones this repository at the base commit, records `run`,
`experiment`, `arm`, `workload` and `policy.*` context rows before the first
spawn, then dispatches headless agents (`harness/worker.sh`) into one worktree
each and lands their work with `pact merge --verify`. `XB_CAP` sets the
concurrency cap (default 2) and `XB_EXPERIMENT` the experiment label. The
harness was written for the Experiment B pilot (pact
`docs/studies/adaptive-agent-fleet-engineering/experiment-b-pilot.md`) and
moved here with its NicoloBros specifics removed.
