# field.py <folder of the logs>: how every test ended in each run of field.sh
import os, re, sys
from pathlib import Path
from lines import whole_lines
folder = Path(sys.argv[1]); runs = ["after1", "after2", "after-alone", "before1", "before2", "before-alone"]; found = {}
def say(line):
    print("SUM", line)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as out: print("-", line, file=out)
for run in runs:
    text = whole_lines((folder / f"{run}-test.log").read_text(encoding="utf-8", errors="replace")); ends = {}
    for kind in ("started", "passed", "failed", "skipped"):
        for name in re.findall(rf"Test Case '([^'\n]*)' {kind}", text): ends[name] = "stopped" if kind == "started" else kind
    order = list(dict.fromkeys(re.findall(r"^Test Case '(\w+)[./][^'\n]*' started", text, re.M)))
    if "alone" not in run: say(f"{run}, the order of the classes: {', '.join(order)}")
    found[run] = ends; say(f"{run}: " + ", ".join(f"{kind} {list(ends.values()).count(kind)}" for kind in ("passed", "failed", "skipped", "stopped")))
bad = ("failed", "stopped"); names = sorted({n for ends in found.values() for n, end in ends.items() if end in bad} | set(found["after-alone"]) | set(found["before-alone"]))
say("name | " + " | ".join(runs))
for name in names: say(f"{name} | " + " | ".join(found[run].get(name, "not there") for run in runs))
only = [n for n in names if any(found[r].get(n) in bad for r in runs[:3]) and not any(found[r].get(n) in bad for r in runs[3:])]
say(f"fail after the change and never before it: {len(only)} {' '.join(only)}")
sys.exit(bool(only) or min(len(found[r]) for r in ("after1", "after2", "before1", "before2")) < 100 or min(len(found[r]) for r in ("after-alone", "before-alone")) != 3)
