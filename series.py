# series.py <folder of the logs>: one line for every test that did not pass everywhere: how it ended in each run. Fails if a name fails in both whole runs after the change and in none before it.
import os, re, sys
from pathlib import Path
runs = ["after1", "after2", "after-alone", "before1", "before2", "before-alone"]; found = {}
def say(line):
    print("SUM", line)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as out: print("-", line, file=out)
for run in runs:
    text = (Path(sys.argv[1]) / f"{run}-test.log").read_text(encoding="utf-8", errors="replace"); found[run] = {}
    for kind in ("started", "passed", "failed", "skipped"):
        for name in re.findall(rf"^Test Case '([^']*)' {kind}", text, re.M): found[run][name] = "stopped" if kind == "started" else kind
    say(f"{run}: " + ", ".join(f"{kind} {sum(one == kind for one in found[run].values())}" for kind in ("passed", "failed", "skipped", "stopped")))
order = [name for name in found["after1"]]
say("the order of the shared names is the same in the whole runs: " + str(all([n for n in found[r] if n in found["after1"] and n in found["before1"]] == [n for n in order if n in found["before1"]] for r in ("after2", "before1", "before2"))))
bad, only = ("failed", "stopped"), []
say("name | " + " | ".join(runs))
for name in sorted({n for run in runs for n, end in found[run].items() if end in bad}):
    ends = [found[run].get(name, "not there") for run in runs]; say(f"{name} | " + " | ".join(ends))
    if ends[0] in bad and ends[1] in bad and ends[3] not in bad and ends[4] not in bad: only.append(name)
say(f"fail in both whole runs after the change and in none before it: {len(only)} {' '.join(only)}")
sys.exit(bool(only) or not found["after1"] or not found["before1"])
