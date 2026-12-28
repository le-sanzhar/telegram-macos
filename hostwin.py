# hostwin.py <folder of the logs>: how every test ended in each run of hostwin.sh, and which tests did not start in the whole run
import os, re, sys
from pathlib import Path
from lines import whole_lines
folder = Path(sys.argv[1]); kinds = ["whole", "rest1", "rest2", "alone"]; runs = [f"{side}-{kind}" for side in ("after", "before") for kind in kinds]; found, times = {}, {}
def say(line):
    print("SUM", line)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as out: print("-", line, file=out)
def short(name): return ".".join(re.split(r"[./]", name)[-2:])
for run in runs:
    text = whole_lines((folder / f"{run}-test.log").read_text(encoding="utf-8", errors="replace")); ends = {}
    for name, kind, seconds in re.findall(r"Test Case '([^'\n]*)' (started|passed|failed|skipped)(?: \((\d+\.?\d*))?", text):
        ends[short(name)] = "stopped" if kind == "started" else kind; times[run, short(name)] = seconds
    found[run] = ends; say(f"{run}: started {len(ends)}, " + ", ".join(f"{kind} {list(ends.values()).count(kind)}" for kind in ("passed", "failed", "skipped", "stopped")))
common = set(found["after-rest1"]) & set(found["before-rest1"]); order = [n for n in found["after-rest1"] if n in common]
say(f"the order of the {len(common)} shared names is the same: " + str(all([n for n in found[run] if n in common] == [n for n in order if n in found[run]] for run in runs if "alone" not in run)))
for side in ("after", "before"):
    late = [n for n in found[f"{side}-rest1"] if n not in found[f"{side}-whole"]]; say(f"{side}: not started in the whole run: {len(late)}")
    for name in late: say(f"  {name}: {found[f'{side}-rest1'][name]}, {found[f'{side}-rest2'].get(name, 'not there')}")
bad = ("failed", "stopped"); say("name | " + " | ".join(runs))
for name in sorted({n for run in runs for n, end in found[run].items() if end in bad} | set(found["after-alone"]) | set(found["before-alone"])):
    say(f"{name} | " + " | ".join(found[run].get(name, "not there") + (f" {times[run, name]}" if times.get((run, name)) else "") for run in runs))
only = [n for n in found["after-rest1"] if any(found[f"after-{k}"].get(n) in bad and found[f"before-{k}"].get(n) not in bad for k in kinds)]
say(f"worse after the change in a run of the same kind: {len(only)} {' '.join(only)}")
sys.exit(bool(only) or min(len(found[r]) for r in runs if "rest" in r) < 100)
