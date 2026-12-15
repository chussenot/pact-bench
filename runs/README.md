# Run records

One directory per run, as `harness/collect.sh` left it, without the worktrees,
build caches and worker logs (those hold tool output and are not kept).

| Runs | What | Harness | Base |
|---|---|---|---|
| `pb-dry-1` | 1-agent dry run, cap 1 | `0938816` | `02fc2a1` |
| `fleet-6di15` | pact-6di.15 field run: cap 4, batch merges | `202ebf8` | `02fc2a1` |
| `pb-b01-A` … `pb-b10-A` | Experiment B: arm A `plan next`, arm B oldest-ready-first, cap 2 | `5c4d4c0` | `c03f73d` |
| `pb-a01-c1` … `pb-a20-c8` | Experiment A: caps 1, 2, 4, 8 | `5c4d4c0` | `c03f73d` |
| `pb-d00` … `pb-d10` | Experiment D: structured against free-text handoffs on the chain alone, cap 1; `pb-d00` is the dry run | `34313c2`, task list cut to the chain | `c03f73d` |
| `pb-e00` … `pb-e10` | Experiment E: workers merging the mainline before they commit (even runs) against not (odd runs), workload v3, cap 8, up to 3 reworks; `pb-e00` is the dry run | `648e01b`, with `workload-v3/`'s task list and plan | `7e79d90` |
| `wt-field` | pact-02v.1 worktrunk field run (second attempt), with its driver | — | `c03f73d` |

Files: `events.jsonl` and `messages.jsonl` are pact's ledger and mail for the
run; `plan.json` the plan snapshot; `harness.jsonl` the harness's own log
(dispatch, merged, idle); `next/` every `pact plan next` answer the dispatcher
read; `friction.json` recount's export, regenerated at recount `07c294b` so it carries each run's time to its last verified merge; `measures.json`, `measures.txt`
and `cost.tsv` what `collect.sh` derived. pact 0.23.0 throughout.

Not kept: `pb-b01-A-aborted`, Experiment B's first run on base `02fc2a1`,
stopped when `fleet-6di15` showed the union-merge defect; and the first
`wt-field` attempt, which hit a usage limit and landed nothing.

The write-ups are in pact, `docs/studies/adaptive-agent-fleet-engineering/`
(`experiment-a.md`, `experiment-b.md`) and `docs/studies/worktrunk.md`.
To recompute a table: `harness/measure.py` over a run directory, or read
`measures.json`.

With recount at that commit or later, the two experiments are one command each:

```sh
recount experiment runs/pb-b*/friction.json --metric run.time_to_last_verified_merge --better lower
recount experiment runs/pb-a*/friction.json --metric run.time_to_last_verified_merge --better lower --by policy.concurrency-cap
```

Experiment D is analysed per edge, not per run:
`python3 harness/experiment-d-edges.py runs`.

Experiment E: `recount experiment runs/pb-e0[1-9]/friction.json
runs/pb-e10/friction.json --by worker-sync --metric
run.time_to_last_verified_merge --better lower`.
