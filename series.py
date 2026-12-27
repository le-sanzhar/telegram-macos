# series.py <part> <folder of the logs>: "whole" gives one line for every test that did not pass everywhere, how it ended in each run; "plugins" and "calls" list the runs by themselves
import os, re, sys
from pathlib import Path
part, folder = sys.argv[1], Path(sys.argv[2])
def say(line):
    print("SUM", line)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as out: print("-", line, file=out)
def ends(run):  # the names in the order of their start and how each one ended
    text, found = (folder / f"{run}-test.log").read_text(encoding="utf-8", errors="replace"), {}
    for kind in ("started", "passed", "failed", "skipped"):
        for name in re.findall(rf"^Test Case '([^']*)' {kind}", text, re.M): found[name] = "stopped" if kind == "started" else kind
    return found
def row(run, count): return [" ".join(ends(f"{run}{i}").values()) or "nothing ran" for i in range(1, count + 1)]
if part == "calls":
    after, before = row("after-call", 10), row("before-call", 10)
    for side, ended in (("after", after), ("before", before)): say(f"the call button by itself, {side}: passed {ended.count('passed')} of 10: " + ", ".join(ended))
    # after the change the test may not end worse than before it
    sys.exit("nothing ran" in after + before or after.count("passed") < before.count("passed"))
if part == "plugins":
    header, half, pairs = row("after-header", 3), row("half-header", 3), [ends(f"after-pair{i}") for i in range(1, 6)]
    say("the header of a plugin panel, after: " + ", ".join(header) + "; with the panels of the commit before: " + ", ".join(half))
    for i, pair in enumerate(pairs, 1): say(f"both tests, run {i}: " + (", then ".join(f"{re.split(r'[./]', name)[-1]} {end}" for name, end in pair.items()) or "nothing ran"))
    order = all(len(pair) == 2 and "Header" in list(pair)[0] for pair in pairs); say(f"the header ran before its neighbour each time: {order}")
    good = header == ["passed"] * 3 and half == ["failed"] * 3 and order and all(end == "passed" for pair in pairs for end in pair.values())
    say("the header of a plugin panel is " + ("proven" if good else "NOT proven")); sys.exit(not good)
runs = ["after1", "after2", "after-alone", "before1", "before2", "before-alone"]; found = {run: ends(run) for run in runs}
for run in runs: say(f"{run}: " + ", ".join(f"{kind} {list(found[run].values()).count(kind)}" for kind in ("passed", "failed", "skipped", "stopped")))
order = list(found["after1"])
say("the order of the shared names is the same in the whole runs: " + str(all([n for n in found[r] if n in found["after1"] and n in found["before1"]] == [n for n in order if n in found["before1"]] for r in ("after2", "before1", "before2"))))
bad, only = ("failed", "stopped"), []
say("name | " + " | ".join(runs))
for name in sorted({n for run in runs for n, end in found[run].items() if end in bad}):
    how = [found[run].get(name, "not there") for run in runs]; say(f"{name} | " + " | ".join(how))
    if how[0] in bad and how[1] in bad and how[3] not in bad and how[4] not in bad: only.append(name)
say(f"fail in both whole runs after the change and in none before it: {len(only)} {' '.join(only)}")
sys.exit(bool(only) or not found["after1"] or not found["before1"])
