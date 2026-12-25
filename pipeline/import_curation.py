"""
Sinosphere — import curated data from curation/sinosphere_curation.xlsx into app assets.

Writes app/assets/data/:
  component_curation.json   symbol -> {hv, vi, en, noteVi, noteEn, icon}
  part_type_overrides.json  charSymbol -> {componentSymbol: type}
  story_overrides.json      charSymbol -> {vi?, en?, kind?}

Any non-empty edited cell is imported (status is only for tracking).
Icons: files listed in Components.icon_file / Images.file_name are copied from
curation/images/ (and curation/images/incoming/<symbol>.svg wins) to
app/assets/component_icons/.

Run:  python3 pipeline/import_curation.py [--dry-run]
"""
import json
import shutil
import sys
from pathlib import Path

from openpyxl import load_workbook

ROOT = Path(__file__).resolve().parent.parent
XLSX = ROOT / "curation" / "sinosphere_curation.xlsx"
IMG = ROOT / "curation" / "images"
OUT = ROOT / "app" / "assets" / "data"
ICONS = ROOT / "app" / "assets" / "component_icons"
TYPES = {"semantic", "phonetic", "iconic"}


def rows(wb, name):
    ws = wb[name]
    it = ws.iter_rows(values_only=True)
    head = list(next(it))
    for r in it:
        yield {h: (v.strip() if isinstance(v, str) else v) for h, v in zip(head, r)}


def main():
    dry = "--dry-run" in sys.argv
    wb = load_workbook(XLSX, data_only=True)
    problems = []

    # icons: Images.file_name (manual) > Components.icon_file; incoming/<symbol>.svg wins
    icon_for = {}
    for r in rows(wb, "Components"):
        if r["icon_file"]:
            icon_for[r["symbol"]] = r["icon_file"]
    for r in rows(wb, "Images"):
        if r["file_name"]:
            icon_for[r["symbol"]] = r["file_name"]
    for f in (IMG / "incoming").glob("*"):
        if f.suffix.lower() == ".svg":
            icon_for[f.stem] = f"incoming/{f.name}"
        elif f.suffix.lower() in (".png", ".jpg"):
            problems.append(f"incoming/{f.name}: raster icons not supported yet — provide SVG")

    comp = {}
    for r in rows(wb, "Components"):
        s = r["symbol"]
        e = {}
        hv = r["HV_curated"] or r["HV_db"]
        if r["HV_curated"]:
            e["hv"] = r["HV_curated"]
        elif hv:
            e["hv"] = hv
        for col, key in (("VI_curated", "vi"), ("EN_curated", "en"),
                         ("sound_note_vi", "noteVi"), ("sound_note_en", "noteEn")):
            if r[col]:
                e[key] = r[col]
        if s in icon_for:
            f = IMG / icon_for[s]
            if f.exists():
                e["icon"] = f"{f.stem}.svg" if not icon_for[s].startswith("incoming") else f"{s}.svg"
            else:
                problems.append(f"{s}: icon file missing ({icon_for[s]})")
        if any(k in e for k in ("vi", "en", "noteVi", "noteEn", "icon")) or r["HV_curated"]:
            comp[s] = e

    ptypes, seen = {}, set()
    for r in rows(wb, "PartTypes"):
        t = r["type_confirmed"]
        if not t:
            continue
        if t not in TYPES:
            problems.append(f'PartTypes {r["key"]}: bad type "{t}"')
            continue
        k = (r["char"], r["component"])
        if k in seen:
            problems.append(f"PartTypes duplicate {k}")
        seen.add(k)
        ptypes.setdefault(r["char"], {})[r["component"]] = t

    stories = {}
    defs = {}
    for r in rows(wb, "Stories"):
        e = {}
        if r["story_vi_edited"]:
            e["vi"] = r["story_vi_edited"]
        en = r["story_en_edited"] or r["story_en"]
        if en:
            e["en"] = en
        if r["story_kind"]:
            if r["story_kind"] in ("mnemonic", "etymological"):
                e["kind"] = r["story_kind"]
            else:
                problems.append(f'Stories {r["char"]}: bad kind "{r["story_kind"]}"')
        if e:
            stories[r["char"]] = e
        d = {}
        for col, key in (("EN_def_curated", "en"), ("VI_def_curated", "vi"), ("HV_curated", "hv"),
                         ("pinyin_curated", "py")):
            if r.get(col):
                d[key] = str(r[col]).strip()
        if d:
            defs[r["char"]] = d

    print(f"component_curation : {len(comp)} (icons: {sum('icon' in v for v in comp.values())})")
    print(f"part_type_overrides: {len(ptypes)} chars, {sum(len(v) for v in ptypes.values())} parts")
    print(f"story_overrides    : {len(stories)} (en: {sum('en' in v for v in stories.values())})")
    print(f"char_definitions   : {len(defs)}")
    for p in problems:
        print("WARN", p)
    if dry:
        return
    OUT.mkdir(parents=True, exist_ok=True)
    ICONS.mkdir(parents=True, exist_ok=True)
    for old in ICONS.glob("*.svg"):
        old.unlink()
    for s, e in comp.items():
        if "icon" in e:
            src = IMG / icon_for[s]
            shutil.copy(src, ICONS / e["icon"])
    for name, data in (("component_curation.json", comp),
                       ("part_type_overrides.json", ptypes),
                       ("story_overrides.json", stories),
                       ("char_definitions.json", defs)):
        (OUT / name).write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":"),
                                           sort_keys=True), encoding="utf8")
    print("Wrote", OUT)


if __name__ == "__main__":
    main()
