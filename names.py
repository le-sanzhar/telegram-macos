# names.py <side> <exit> <seconds> <folder>: counts the tests of a log and keeps the names. "compare" says which failures are only there after the change.
import os, re, sys
from pathlib import Path
side, code, seconds, folder = sys.argv[1], sys.argv[2], sys.argv[3], Path(sys.argv[4])
who = f"{os.environ['WORK']} {os.environ['PACKAGE']} {os.environ['RUNNER_OS']}"
def names(one):
    text = (folder / f"{one}-test.log").read_text(encoding="utf-8", errors="replace"); found = {}
    for kind in ("started", "passed", "failed", "skipped"): found[kind] = set(re.findall(rf"^Test Case '([^']*)' {kind}", text, re.M))
    found["stopped"] = found["started"] - found["passed"] - found["failed"] - found["skipped"]; return found, text
def say(line):
    print("SUM", line)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as out: print("-", line, file=out)
if side == "compare":
    after, before = names("after")[0], names("before")[0]
    new = sorted((after["failed"] | after["stopped"]) - before["failed"] - before["stopped"])
    say(f"{who}: failures only after the change: {len(new)}")
    for name in new: say(f"  {name} ({'passed before' if name in before['passed'] else 'did not run before'})")
    sys.exit(bool(new))
found, text = names(side); bad = sorted(found["failed"] | found["stopped"])
say(f"{who} {side}: exit {code} in {seconds} s, " + ", ".join(f"{kind} {len(found[kind])}" for kind in ("started", "passed", "failed", "skipped", "stopped")))
for name in bad: say(f"  {'failed' if name in found['failed'] else 'did not finish'}: {name}")
listed = folder / f"{side}-list.log"
if listed.exists():
    known = {f"{one}.{test}" for one, test in re.findall(r"^\w+\.(\w+)/(\w+)", listed.read_text(encoding="utf-8", errors="replace"), re.M)}
    missing = sorted(known - found["started"])
    say(f"{who} {side}: the package has {len(known)} tests, not started: {len(missing)}" if known else f"{who} {side}: the list of tests is empty, so the tests that didn't start are not known")
    for name in missing: say(f"  not started: {name}")
for line in sorted(set(re.findall(r"^.*(?:error: |Fatal error|Program crashed).*$", text, re.M)))[:40]: print(line[:400])
for line in re.findall(r"^.*Test run with \d+ tests?.*$", text, re.M): say(f"{who} {side}, Swift Testing: {line.strip()[:200]}")
(folder / f"{side}.again").write_text("(" + "|".join(sorted({re.split(r"[./]", name)[-1] for name in bad})) + ")" if bad else "")
if not bad and code == "0" and found["started"]: (folder / f"{side}.good").write_text("")
elif not bad: say(f"{who} {side}: no failed test, but the run ended with {code} or nothing ran"); print(text[-6000:])
