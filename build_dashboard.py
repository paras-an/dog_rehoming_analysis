"""Embed aggregate R outputs in the offline dashboard."""
import base64
import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DOCS = ROOT / "docs"

def load_table(filename):
    with (DOCS / filename).open(newline="", encoding="utf-8") as source:
        return list(csv.DictReader(source))

def parse_number(value):
    try:
        return float(value)
    except ValueError:
        return value

breeds = load_table("breeds.csv")
for row in breeds:
    row["name"] = row.pop("")
payload = {
    "breeds": breeds,
    "pairs": load_table("comparisons.csv"),
    "cleaning": load_table("cleaning.csv")[0],
}
for row in payload["breeds"] + payload["pairs"] + [payload["cleaning"]]:
    for key, value in row.items():
        row[key] = parse_number(value)

template = (ROOT / "dashboard.html").read_text(encoding="utf-8")
art = base64.b64encode((ROOT / "dogs.png").read_bytes()).decode("ascii")
template = template.replace("ART_HERE", "data:image/png;base64," + art)
results = json.dumps(payload, allow_nan=False).replace("<", "\\u003c")
(DOCS / "index.html").write_text(template.replace("RESULTS_HERE", results), encoding="utf-8")
