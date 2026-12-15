"""check.py <scratch-dir>: does workload v3 contain what it claims? No model.

Builds one branch per seeded bead from its reference solution, then for every
pair asks git for a dry-run merge, and runs the tests on every pair that merges.
Expected: the six pb-o pairs conflict; pb-m1a+pb-m1b and pb-m2a+pb-m2b merge and
fail; every other pair merges and passes. Exits 1 on any other result."""
import itertools, json, os, subprocess, sys

here = os.path.dirname(os.path.abspath(__file__))
src = os.path.dirname(here)
out = os.path.abspath(sys.argv[1])
repo = os.path.join(out, "repo")
tasks = json.load(open(os.path.join(here, "tasks.json")))
base = tasks["base_commit"]
env = dict(os.environ, CARGO_TARGET_DIR=os.path.join(out, "target"))

def sh(cmd, cwd=repo, check=True):
    p = subprocess.run(cmd, shell=True, cwd=cwd, env=env, capture_output=True, text=True)
    if check and p.returncode:
        sys.exit(f"{cmd}\n{p.stdout}{p.stderr}")
    return p

def green(test=None):
    ok = sh("cargo test -q && ! cargo build --all-targets 2>&1 | grep -q '^warning'", check=False).returncode == 0
    if ok and test:
        ok = "1 passed" in sh(f"cargo test -q -- --exact {test}", check=False).stdout
    return ok

os.makedirs(out)
sh(f"git clone -q --no-hardlinks {src} {repo}", cwd=out)
for k in ("user.name", "user.email"):
    sh(f"git config {k} \"$(git -C {src} config {k})\"")
beads = [t for t in tasks["tasks"] if os.path.exists(os.path.join(here, "reference", t["id"] + ".sh"))]
for t in beads:
    sh(f"git checkout -q -B ref/{t['id']} {base} && sh {here}/reference/{t['id']}.sh && git add -A && git commit -q -m {t['id']}")
    assert green(t["test"]), f"{t['id']} does not pass alone"
want_conflict = {frozenset(p) for p in itertools.combinations([t["id"] for t in beads if t["class"] == "overlap"], 2)}
want_red = {frozenset(("pb-m1a", "pb-m1b")), frozenset(("pb-m2a", "pb-m2b"))}
got_conflict, got_red, clean = set(), set(), 0
for a, b in itertools.combinations([t["id"] for t in beads], 2):
    p = sh(f"git merge-tree --write-tree --merge-base {base} ref/{a} ref/{b}", check=False)
    if p.returncode == 1:
        got_conflict.add(frozenset((a, b)))
        continue
    clean += 1
    sh(f"git checkout -q --detach {p.stdout.split()[0]}^{{tree}} 2>/dev/null || git read-tree -u --reset {p.stdout.split()[0]}")
    if not green():
        got_red.add(frozenset((a, b)))
    sh(f"git checkout -q -f ref/{a}")
show = lambda s: sorted("+".join(sorted(x)) for x in s)
print(json.dumps({"beads": len(beads), "pairs": len(beads) * (len(beads) - 1) // 2, "predicted_conflicts": show(got_conflict),
                  "merge_cleanly": clean, "merge_cleanly_and_fail": show(got_red)}, indent=1))
sys.exit(0 if got_conflict == want_conflict and got_red == want_red else 1)
