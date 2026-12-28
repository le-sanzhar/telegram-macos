# names.py <side> <exit> <seconds> <folder>: counts the tests of a log and keeps the names. "compare" says which failures are only there after the change.
import os, re, sys
from pathlib import Path
from lines import whole_lines
side, code, seconds, folder = sys.argv[1], sys.argv[2], sys.argv[3], Path(sys.argv[4])
who = f"{os.environ['WORK']} {os.environ['PACKAGE']} {os.environ['RUNNER_OS']}"
def names(one):
    text = whole_lines((folder / f"{one}-test.log").read_text(encoding="utf-8", errors="replace")); found = {}
    for kind in ("started", "passed", "failed", "skipped"): found[kind] = set(re.findall(rf"{'^' if kind == 'started' else ''}Test Case '([^']*)' {kind}", text, re.M))
    found["stopped"] = found["started"] - found["passed"] - found["failed"] - found["skipped"]
    # another output can tear the line of an end, on Windows most of all. XCTest counts the tests itself: when it executed every test that started and none failed, those without a line passed too
    counts = [(int(n), int(f)) for n, f in re.findall(r"Executed (\d+) tests?, with (?:\d+ tests? skipped and )?(\d+) failures?", text)]
    whole = bool(counts) and max(counts) == (len(found["started"]), 0) and not found["failed"]
    found["torn"] = found["stopped"] if whole else set()
    found["stopped"] = found["stopped"] - found["torn"]; found["passed"] = found["passed"] | found["torn"]; return found, text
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
for name in sorted(found["torn"]): say(f"  no line of its end, but XCTest itself counted {len(found['started'])} of {len(found['started'])} tests without a failure: {name}")
for line in re.findall(r"^.*Executed \d+ tests?.*$", text, re.M)[-2:]: print(ascii(line[:300]))
lines = text.split("\n")  # a test without an end: what the log says around its start and wherever its name comes again
for name in sorted(found["stopped"] | found["torn"]):
    for at in [i for i, line in enumerate(lines) if name in line][:3]: print(f"--- {side}, raw lines around line {at + 1}, {name}"); print("\n".join(ascii(line[:400]) for line in lines[max(0, at - 5):at + 15]))
(folder / f"{side}.stopped").write_text("(" + "|".join(sorted({re.split(r"[./]", name)[-1] for name in found["stopped"]})) + ")" if found["stopped"] else "")
for line in sorted(set(re.findall(r"^.*(?:error: |Fatal error|Program crashed).*$", text, re.M)))[:40]: print(line[:400])
for line in re.findall(r"^.*Test run with \d+ tests?.*$", text, re.M): say(f"{who} {side}, Swift Testing: {line.strip()[:200]}")
(folder / f"{side}.again").write_text("(" + "|".join(sorted({re.split(r"[./]", name)[-1] for name in bad})) + ")" if bad else "")
if not bad and code == "0" and found["started"]: (folder / f"{side}.good").write_text("")
elif not bad: say(f"{who} {side}: no failed test, but the run ended with {code} or nothing ran"); print(text[-6000:])
