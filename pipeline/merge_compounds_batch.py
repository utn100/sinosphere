#!/usr/bin/env python3
"""Merge reviewed compound-word cards (vocabulary.json format) into
curation/sinosphere_compounds.xlsx.

  python3 pipeline/merge_compounds_batch.py FILE_OR_DIR... [--dry-run] [--force]

Card: {word_key_id, word, pinyin, han_viet, en, vi, examples:[{key,n,zh,pinyin,en,vi}]}
 (also accepts english_definition / vietnamese_definition and chinese/english/vietnamese).
Rows are matched by id (word_key_id) and verified against `word`; examples by key,
and only when the Chinese sentence is identical.
Never touches rows whose status is approved/done unless --force. Draft/empty cells are filled.
"""
import json, re, sys, unicodedata, shutil, datetime
from pathlib import Path
from openpyxl import load_workbook

ROOT = Path(__file__).resolve().parent.parent
XLSX = ROOT / "curation" / "sinosphere_compounds.xlsx"
REPORT = ROOT / "curation" / "merge_compounds_report.txt"
LOCKED = {"approved", "done"}


def plain(s):
    s = re.sub("[uūúǔù]:", "ü", unicodedata.normalize("NFC", (s or "").lower()))
    s = re.sub("[ǖǘǚǜü]", "v", s)                     # keep ü distinct from u
    s = unicodedata.normalize("NFD", s)
    s = "".join(c for c in s if not unicodedata.combining(c))
    return re.sub(r"[^a-z]", "", s)


def first(d, *keys):
    for k in keys:
        v = d.get(k)
        if isinstance(v, list):
            v = " / ".join(map(str, v))
        if v not in (None, ""):
            return str(v).strip()
    return ""


def load_cards(paths):
    files = []
    for p in map(Path, paths):
        files += sorted(p.glob("*.json")) if p.is_dir() else [p]
    cards = []
    for f in files:
        d = json.load(open(f, encoding="utf8"))
        if isinstance(d, dict):
            d = d.get("words") or d.get("items") or [d]
        for c in d:
            if not isinstance(c, dict) or not c.get("word"):
                sys.exit(f"ERROR: unrecognised card in {f}: {str(c)[:80]}")
            cards.append((f.name, c))
    return cards


def sheet(wb, name):
    ws = wb[name]
    head = [c.value for c in ws[1]]
    return ws, {h: i + 1 for i, h in enumerate(head)}


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    dry, force = "--dry-run" in sys.argv, "--force" in sys.argv
    if not args:
        sys.exit(__doc__)
    cards = load_cards(args)
    wb = load_workbook(XLSX)
    cws, cc = sheet(wb, "Compounds")
    ews, ec = sheet(wb, "Examples")
    byid = {cws.cell(r, cc["id"]).value: r for r in range(2, cws.max_row + 1)}
    byword = {cws.cell(r, cc["word"]).value: r for r in range(2, cws.max_row + 1)}
    exrow = {ews.cell(r, ec["key"]).value: r for r in range(2, ews.max_row + 1)}
    log, n_ok, n_fill, n_over, n_empty = [], 0, 0, 0, 0

    def put(ws, col, r, val, why):
        nonlocal n_fill, n_over
        if not val:
            return
        cell = ws.cell(r, col)
        old = cell.value
        if old == val:
            return
        if old not in (None, ""):
            n_over += 1
            log.append(f"  overwrite {ws.title}!r{r} was {str(old)[:50]!r} -> {val[:50]!r}")
        else:
            n_fill += 1
        if not dry:
            cell.value = val

    for src, c in cards:
        w = c["word"]
        r = byid.get(c.get("word_key_id") or c.get("key")) or byword.get(w)
        if not r:
            log.append(f"SKIP {w} ({src}): not in workbook (single-character or out of scope)")
            continue
        if cws.cell(r, cc["word"]).value != w:
            log.append(f"SKIP {w}: id {c.get("word_key_id") or c.get("key")} belongs to {cws.cell(r, cc['word']).value}")
            continue
        status = (cws.cell(r, cc["status"]).value or "").lower()
        if status in LOCKED and not force:
            log.append(f"SKIP {w}: status={status} (use --force)")
            continue
        notes, problems = [], False
        has_text = any(first(c, *k) for k in (("han_viet", "hanViet"), ("en", "english_definition", "en_definition"), ("vi", "vietnamese_definition", "vi_definition"))) \
            or any(first(e, "en", "english") or first(e, "vi", "vietnamese") for e in c.get("examples") or [])
        if not has_text:
            n_empty += 1
            continue
        dbpy = cws.cell(r, cc["pinyin"]).value or ""
        py = first(c, "pinyin")
        fixed = cws.cell(r, cc["pinyin_fix"]).value or ""
        if py and plain(py) != plain(dbpy) and plain(py) != plain(fixed):
            # id and word already verified, so a different reading is a heteronym / a wrong DB
            # reading (e.g. 重点 DB chóng diǎn, card zhòngdiǎn): merge, record the reading, flag it.
            log.append(f"  {w}: pinyin {py!r} differs from DB {dbpy!r} - merged, pinyin_fix set, see notes")
            if not dry and not cws.cell(r, cc["notes"]).value:
                cws.cell(r, cc["notes"]).value = f"[merge] DB pinyin {dbpy!r} differs from card {py!r}"
        curfix = fixed or dbpy
        if py and py.replace(" ", "").lower() != curfix.replace(" ", "").lower():
            put(cws, cc["pinyin_fix"], r, py, "py")
        hv = first(c, "han_viet", "hanViet").upper()
        put(cws, cc["HV_curated"], r, hv, "hv")
        put(cws, cc["EN_curated"], r, first(c, "en", "english_definition", "en_definition"), "en")
        put(cws, cc["VI_curated"], r, first(c, "vi", "vietnamese_definition", "vi_definition"), "vi")
        for e in c.get("examples") or []:
            k = e.get("key") or f"{cws.cell(r, cc['id']).value}|{e.get('n')}"
            er = exrow.get(k)
            zh = first(e, "zh", "chinese")
            if not er or ews.cell(er, ec["zh"]).value != zh:
                log.append(f"  {w}: example {k} not matched (sentence differs) - skipped")
                continue
            en, vi = first(e, "en", "english"), first(e, "vi", "vietnamese")
            put(ews, ec["en_edited"], er, en, "")
            put(ews, ec["vi_edited"], er, vi, "")
            bad = w not in zh or "(Note" in en or "Lưu ý" in vi
            if bad:
                problems = True
                msg = "[merge] sentence lacks headword or has a note - rewrite"
                log.append(f"  {w}: example {k} needs review: {zh}")
                if not dry:
                    ews.cell(er, ec["notes"]).value = msg
                    ews.cell(er, ec["status"]).value = "draft"
            elif not dry and (en or vi):
                ews.cell(er, ec["status"]).value = "approved"
        if not dry:
            cws.cell(r, cc["status"]).value = "draft" if problems else "approved"
        n_ok += 1

    log.insert(0, f"{'DRY RUN - ' if dry else ''}{datetime.datetime.now():%Y-%m-%d %H:%M}  cards={len(cards)} merged={n_ok} empty cards skipped={n_empty} cells filled={n_fill} overwritten={n_over}")
    if not dry:
        shutil.copy(XLSX, f"/tmp/compounds_backup_before_merge_{datetime.datetime.now():%H%M%S}.xlsx")
        wb.save(XLSX)
    REPORT.write_text("\n".join(log), encoding="utf8")
    print("\n".join(log))


main()
