# alone.py print <file>: the test says how many messages it was given. alone.py count <folder>: how it ended after each neighbour
import os, re, sys
from pathlib import Path
from lines import whole_lines
if sys.argv[1] == "print":
    file = Path(sys.argv[2]); text = file.read_bytes().decode(); old = "        XCTAssertTrue(Self.wait { messages() == 2 })\n"
    if text.count(old) != 1: raise SystemExit("the test looks different")
    new = '        var told = ""\n        XCTAssertTrue(Self.wait {\n            let count = messages(), now = String(describing: count)\n            if now != told { told = now; print("CHECK messages", now) }\n            return count == 2\n        })\n'
    file.write_bytes(text.replace(old, new).encode()); sys.exit()
TEST = "testAPluginSeesNoSecretChatNoHiddenChatAndNothingInTheHiddenSpace"
def say(line):
    print("SUM", line)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as out: print("-", line, file=out)
def rank(path): return [n for n, start in enumerate(("alone", "model", "class", "without", "pair")) if path.name.startswith(start)] + [path.name]
for log in sorted(Path(sys.argv[2]).glob("*-test.log"), key=rank):
    text = whole_lines(log.read_text(encoding="utf-8", errors="replace")); ends = {n: e for n, e in re.findall(r"Test Case '([^'\n]*)' (passed|failed|skipped)", text)}
    mine = next((e for n, e in ends.items() if n.endswith(TEST)), "no end"); others = [f"{re.split(r'[./]', n)[-1]} {e}" for n, e in ends.items() if e == "failed" and not n.endswith(TEST)]
    lines = sorted(set(re.findall(rf"AccountMediaTests\.swift:(\d+): error: [^:\n]*{TEST}", text)))
    say(f"{log.name[:-9]}: {len(ends)} tests, the test {mine}, given {', '.join(re.findall(r'CHECK messages (.*)', text)) or 'nothing said'}" + (f", lines {' '.join(lines)}" if lines else "") + (f"; also failed: {', '.join(others)}" if others else ""))
