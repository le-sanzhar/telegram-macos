# saving.py order <late|first|firstslow> <file>: puts the ban of the chat after the answer of the database, or before the question. saving.py count <folder>: how the runs of saving.sh ended
import os, re, sys
from collections import Counter
from pathlib import Path
from lines import whole_lines
if sys.argv[1] == "order":
    file = Path(sys.argv[3]); text = file.read_bytes().decode()
    ask, ban = "            viewer.copy()\n            for _ in 0 ..< 2 { viewer.saveAs() }\n", "            if isLockedLate { forbid() }\n"
    wait = "            if isLockedLate { Thread.sleep(forTimeInterval: 0.3) }\n"
    forms = {"none": ask + ban, "late": ask + wait + ban, "first": ban + ask, "firstslow": ban + ask + wait}
    now = [f for f in ("late", "firstslow", "first", "none") if text.count(forms[f]) == 1]
    if not now: raise SystemExit("the test looks different")
    file.write_bytes(text.replace(forms[now[0]], forms[sys.argv[2]]).encode()); print("the order of the ban:", now[0], "->", sys.argv[2]); sys.exit()
def say(line):
    print("SUM", line)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as out: print("-", line, file=out)
groups = {}
for log in Path(sys.argv[2]).glob("*-test.log"): groups.setdefault(re.sub(r"-\d+-test\.log$", "", log.name), []).append(log)
for group in ("after-quiet", "after-busy", "before-quiet", "before-busy", "before-late", "before-first-quiet", "before-first-busy", "before-firstslow"):
    ends, errors, tests = Counter(), Counter(), set()
    for log in groups.get(group, []):
        text = whole_lines(log.read_text(encoding="utf-8", errors="replace"))
        started, passed, failed = (set(re.findall(rf"Test Case '([^'\n]*)' {kind}", text)) for kind in ("started", "passed", "failed"))
        tests |= started; ends["runs"] += 1; ends["all passed"] += bool(started) and passed >= started and not failed
        for name in failed: ends["failed " + re.split(r"[./]", name)[-1]] += 1
        for name in started - passed - failed: ends["no end " + re.split(r"[./]", name)[-1]] += 1
        for line, what in set(re.findall(r"GallerySavingTests\.swift:(\d+): error: [^:\n]+ : ([^\n]*)", text)): errors[f"line {line}: {what[:160]}"] += 1
    say(f"{group}, {len(tests)} tests in a run: " + ", ".join(f"{k} {v}" for k, v in ends.items()))
    for what, n in errors.most_common(): say(f"  {n} times, {what}")
