# Reads job.json, checks every value and hands the matrices to the workflow.
import json, os, re
job = json.load(open("job.json"))
rows = {"linux": [], "linux_host": [], "windows": [], "windows_host": []}
def full(value):
    if not re.fullmatch(r"[0-9a-f]{40}", value): raise SystemExit("not a full hash")
    return value
alone = job.get("alone", "")
if not re.fullmatch(r"[A-Za-z0-9_|()./]*", alone): raise SystemExit("a wrong list of names")
for system in ("linux", "windows"):
    for work in job["works"]:
        if not re.fullmatch(r"[a-z-]+", work["name"]): raise SystemExit("a wrong name of a work")
        for text in work[system]:
            package, _, only = text.partition(":")
            if not re.fullmatch(r"[A-Za-z0-9]+", package) or not re.fullmatch(r"[A-Za-z0-9_|()./]*", only): raise SystemExit("a wrong package")
            parts = work.get("parts", {}).get(package, [""]) if system == "linux" else [""]
            if not all(re.fullmatch(r"[a-z]*", part) for part in parts): raise SystemExit("a wrong part")
            for part in parts: rows[system + ("_host" if package in job["host"] else "")].append({"work": work["name"], "commit": full(work["commit"]), "before": full(work["before"]), "package": package, "filter": only, "alone": alone if system == "linux" and package == "TelegramHost" else "", "part": part})
with open(os.environ["GITHUB_OUTPUT"], "a") as out:
    print(f"engine={full(job['engine'])}", file=out)
    for key, value in rows.items(): print(f"{key}={json.dumps(value)}", file=out); print(key, len(value))
