# whole.py <folder of the logs>: how the runs of whole.sh ended, kind by kind, and how long the late ban waited for
import os, re, sys
from collections import Counter
from pathlib import Path
from lines import whole_lines
def say(line):
    print("SUM", line)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as out: print("-", line, file=out)
LATE = "testAFileIsSavedAndCopiedUnderItsOwnNameUnlessItsChatForbidsItEvenAtTheLastMoment"; orders, share = set(), {}
for side in ("after", "before"):
    for kind in ("whole", "class", "earlier", "nopip"):
        ends, errors, sizes, row = Counter(), Counter(), Counter(), []
        for log in sorted(Path(sys.argv[1]).glob(f"{side}-{kind}-*-test.log"), key=lambda p: int(p.name.split("-")[2])):
            text = whole_lines(log.read_text(encoding="utf-8", errors="replace"))
            started = list(dict.fromkeys(re.findall(r"Test Case '([^'\n]*)' started", text))); passed, failed = (set(re.findall(rf"Test Case '([^'\n]*)' {end}", text)) for end in ("passed", "failed"))
            if kind == "whole": orders.add(tuple(started))
            sizes[len(started)] += 1; ends["runs"] += 1; ends["all passed"] += bool(started) and passed >= set(started)
            for name in failed: ends["failed " + re.split(r"[./]", name)[-1]] += 1
            for name in set(started) - passed - failed: ends["no end " + re.split(r"[./]", name)[-1]] += 1
            row.append("F" if any(name.endswith(LATE) for name in failed) else "." if any(name.endswith(LATE) for name in passed) else "?")
            for line, what in set(re.findall(r"(\w+\.swift:\d+): error: [^:\n]+ : ([^\n]*)", text)): errors[f"{line}: {what[:160]}"] += 1
        share[side, kind] = (row.count("F"), len(row))
        say(f"{side} {kind}: " + ", ".join(f"{k} {v}" for k, v in ends.items()) + f"; tests in a run {dict(sizes)}; the late ban, run by run: {''.join(row)}")
        for what, n in errors.most_common(): say(f"  {n} times, {what}")
say(f"the whole runs of both commits have {len(orders)} order(s) of the same names")
say("the late ban failed: " + "; ".join(f"{kind} after {share['after', kind][0]} of {share['after', kind][1]}, before {share['before', kind][0]} of {share['before', kind][1]}" for kind in ("whole", "class", "earlier", "nopip")))
