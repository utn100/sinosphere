"""
Merge reviewed/translated story batches into the curation workbook.

Reads curation/story_batches/out_*.jsonl (id, vi_edit, en, kind, note) and fills the
Stories sheet: story_vi_edited, story_en, story_kind, notes, status.
NEVER overwrites a cell that already has content (your manual edits win).

Run:  python3 pipeline/merge_story_batches.py
"""
import json
from pathlib import Path

from openpyxl import load_workbook

ROOT = Path(__file__).resolve().parent.parent
XLSX = ROOT / "curation" / "sinosphere_curation.xlsx"
BATCHES = ROOT / "curation" / "story_batches"


def main():
    results = {}
    for f in sorted(BATCHES.glob("out_*.jsonl")):
        for line in f.read_text(encoding="utf8").splitlines():
            if line.strip():
                o = json.loads(line)
                results[o["id"]] = o
    wb = load_workbook(XLSX)
    ws = wb["Stories"]
    head = [c.value for c in ws[1]]
    col = {h: i for i, h in enumerate(head)}
    filled = {"vi_edit": 0, "en": 0, "kind": 0}
    seen = 0
    for row in ws.iter_rows(min_row=2):
        o = results.get(row[col["id"]].value)
        if not o:
            continue
        seen += 1

        def put(name, value):
            cell = row[col[name]]
            if value and not cell.value:
                cell.value = value
                return True
            return False

        if put("story_vi_edited", o.get("vi_edit")):
            filled["vi_edit"] += 1
            put("notes", "[auto-review] " + (o.get("note") or "rewritten"))
        if put("story_en", o.get("en")):
            filled["en"] += 1
        if put("story_kind", o.get("kind")):
            filled["kind"] += 1
        if row[col["status"]].value in (None, "", "todo"):
            row[col["status"]].value = "draft"
    wb.save(XLSX)
    print(f"batch results: {len(results)}  matched rows: {seen}  filled: {filled}")


if __name__ == "__main__":
    main()
