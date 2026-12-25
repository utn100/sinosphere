"""
Batch drafting helper for the compound-word workbook (curation/sinosphere_compounds.xlsx).

  python3 pipeline/compound_batches.py make --hsk 1 --size 240     # writes in_*.json
  python3 pipeline/compound_batches.py merge                       # reads out_*.jsonl -> workbook

Output line format (JSONL, one per word):
  {"id": "wrd_…", "vi": "Vietnamese definition", "en_fix": "" | "rewritten English def",
   "hv": "" | "proposed Hán-Việt of the word", "ex": ["vi sentence 1", …], "note": "…"}
merge fills ONLY empty cells (your edits win): VI_curated, EN_curated (xref-style defs),
HV_curated (only where HV_check says differs), Examples.vi; status -> draft.
"""
import argparse
import json
from pathlib import Path

from openpyxl import load_workbook

ROOT = Path(__file__).resolve().parent.parent
XLSX = ROOT / "curation" / "sinosphere_compounds.xlsx"
DIR = ROOT / "curation" / "compound_batches"


def rows(ws):
    it = ws.iter_rows(values_only=True)
    h = list(next(it))
    for r in it:
        yield dict(zip(h, r))


def make(args):
    wb = load_workbook(XLSX, read_only=True)
    ex = {}
    for r in rows(wb["Examples"]):
        ex.setdefault(r["key"].split("|")[0], []).append(r)
    words = [r for r in rows(wb["Compounds"])
             if (args.hsk is None or r["hsk"] == args.hsk) and not r["VI_curated"]]
    if args.skip:
        words = words[args.skip:]
    DIR.mkdir(parents=True, exist_ok=True)
    tag = f"hsk{args.hsk}" if args.hsk else "all"
    for i in range(0, len(words), args.size):
        chunk = words[i:i + args.size]
        out = []
        for r in chunk:
            item = {"id": r["id"], "w": r["word"], "py": r["pinyin"], "en": r["english_def"],
                    "hv_db": r["HV_db"], "hv_chars": r["HV_from_chars"]}
            if r["HV_check"] != "ok":
                item["hv_check"] = r["HV_check"]
            item["ex"] = [{"zh": e["zh"], "en": e["en"]} for e in ex.get(r["id"], [])]
            out.append(item)
        f = DIR / f"in_{tag}_{i // args.size + 1:02d}.json"
        f.write_text(json.dumps(out, ensure_ascii=False, indent=0), encoding="utf8")
        print(f.name, len(out), "words", sum(len(x["ex"]) for x in out), "sentences")


def merge(_):
    res = {}
    for f in sorted(DIR.glob("out_*.jsonl")):
        for line in f.read_text(encoding="utf8").splitlines():
            if line.strip():
                o = json.loads(line)
                res[o["id"]] = o
    wb = load_workbook(XLSX)
    ws = wb["Compounds"]
    col = {c.value: i for i, c in enumerate(ws[1])}
    n = {"vi": 0, "en": 0, "hv": 0, "ex": 0}
    for row in ws.iter_rows(min_row=2):
        o = res.get(row[col["id"]].value)
        if not o:
            continue

        def put(name, v):
            c = row[col[name]]
            if v and not c.value:
                c.value = v
                return True
            return False
        n["vi"] += put("VI_curated", o.get("vi"))
        n["en"] += put("EN_curated", o.get("en_fix"))
        if row[col["HV_check"]].value != "ok":
            n["hv"] += put("HV_curated", (o.get("hv") or "").upper())
        if o.get("note"):
            put("notes", "[auto] " + o["note"])
        if row[col["status"]].value in (None, "", "todo"):
            row[col["status"]].value = "draft"
    we = wb["Examples"]
    ecol = {c.value: i for i, c in enumerate(we[1])}
    for row in we.iter_rows(min_row=2):
        wid, idx = row[ecol["key"]].value.split("|")
        o = res.get(wid)
        if not o or int(idx) > len(o.get("ex") or []):
            continue
        c = row[ecol["vi"]]
        if not c.value and o["ex"][int(idx) - 1]:
            c.value = o["ex"][int(idx) - 1]
            n["ex"] += 1
            if row[ecol["status"]].value in (None, "", "todo"):
                row[ecol["status"]].value = "draft"
    wb.save(XLSX)
    print(f"results: {len(res)} words; filled {n}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    m = sub.add_parser("make")
    m.add_argument("--hsk", type=int)
    m.add_argument("--size", type=int, default=240)
    m.add_argument("--skip", type=int, default=0)
    m.set_defaults(fn=make)
    g = sub.add_parser("merge")
    g.set_defaults(fn=merge)
    a = ap.parse_args()
    a.fn(a)
