"""
Merge reviewed character cards (cjk_cards_batch_*.json) into the curation workbook,
keyed by CHARACTER (ids in the files proved unreliable) and with sanity checks.

Accepted card shapes (all normalised internally):
  nested : {english:{meaning, etymology_memory_trick|memory_trick}, vietnamese:{...}}
  en/vi  : {en:{meaning, memory_trick}, vi:{...}}
  nested2: {meaning:{en,vi}, memory_trick:{en,vi}, etymology:{en,vi} (etymology is ignored)}
  flat   : {char|character, meaning_en, meaning_vi, memory_trick_en|mnemonic_en, memory_trick_vi|mnemonic_vi}
  han_viet / pinyin may be a string ("a / b", "a, b") or a list.

Rules
  * Row = the workbook row whose `char` equals card.character (must be unique).
    A card `id` is only a hint: if it points at a different symbol it is reported and ignored.
  * Cards for a character not in the workbook are skipped and listed.
  * Several cards for one character: identical -> fine; different -> the one whose id
    belongs to that character wins; otherwise skipped and listed for you to decide.
  * Pinyin check: the workbook's (DB) pinyin must be among the card's readings, else the
    card is treated as describing another character -> skipped and listed.
  * Fills EN_def_curated, VI_def_curated, HV_curated (UPPERCASE), story_en_edited,
    story_vi_edited; status -> approved. A non-empty cell is kept unless --force, EXCEPT an
    auto-review rewrite (notes starts with "[auto-review]") which a card replaces.
  * --repair first clears cells that hold ANOTHER character's card text (damage from earlier
    id-keyed merges), so the correct card can be placed.
  * --dry-run only prints the report.

Run:  python3 pipeline/merge_cards_batch.py DIR_OR_FILES... [--repair] [--force] [--dry-run] [--accept=字字…]
Then: python3 pipeline/import_curation.py
"""
import json
import re
import sys
import unicodedata
from collections import defaultdict
from pathlib import Path

from openpyxl import load_workbook

ROOT = Path(__file__).resolve().parent.parent
XLSX = ROOT / "curation" / "sinosphere_curation.xlsx"
COLS = ["EN_def_curated", "VI_def_curated", "HV_curated", "pinyin_curated", "story_en_edited", "story_vi_edited"]


def nfc(s):
    return unicodedata.normalize("NFC", s or "")


def split_list(v):
    if isinstance(v, list):
        return [nfc(str(x)).strip() for x in v if str(x).strip()]
    return [nfc(p).strip() for p in re.split(r"\s*[/,;]\s*", v or "") if p.strip()]


def pick(d, *names):
    for n in names:
        if isinstance(d, dict) and d.get(n):
            return d[n]
    return None


def lang(v, key):
    """value of a {en, vi}-style dict, or None."""
    return v.get(key) if isinstance(v, dict) else None


def normalise(x, src):
    en = x.get("english") or x.get("en") if isinstance(x.get("english") or x.get("en"), dict) else {}
    vi = x.get("vietnamese") or x.get("vi") if isinstance(x.get("vietnamese") or x.get("vi"), dict) else {}
    return {
        "char": x.get("character") or x["char"], "id": x.get("id"), "src": src,
        "pinyin": split_list(x.get("pinyin")),
        "vals": {
            "EN_def_curated": pick(en, "meaning") or x.get("meaning_en") or lang(x.get("meaning"), "en"),
            "VI_def_curated": pick(vi, "meaning") or x.get("meaning_vi") or lang(x.get("meaning"), "vi"),
            "HV_curated": ", ".join(split_list(x.get("han_viet"))).upper() or None,
            "pinyin_curated": " / ".join(split_list(x.get("pinyin"))) or None,
            "story_en_edited": pick(en, "etymology_memory_trick", "memory_trick") or x.get("memory_trick_en") or x.get("mnemonic_en") or lang(x.get("memory_trick"), "en"),
            "story_vi_edited": pick(vi, "etymology_memory_trick", "memory_trick") or x.get("memory_trick_vi") or x.get("mnemonic_vi") or lang(x.get("memory_trick"), "vi"),
        },
    }


def load_cards(paths):
    files = []
    for p in paths:
        p = Path(p).expanduser()
        files += sorted(p.glob("*.json")) if p.is_dir() else [p]
    cards = []
    for f in files:
        d = json.loads(f.read_text(encoding="utf8"))
        for x in (d if isinstance(d, list) else d.get("cards", [])):
            c = normalise(x, f.name)
            if not any(c["vals"][k] for k in COLS if k != "HV_curated" and k != "pinyin_curated"):
                sys.exit(f"{f.name}: card {c['char']} has no recognisable meaning/story fields "
                         f"(keys: {sorted(x)}). Unknown card format - nothing written.")
            cards.append(c)
    return cards


def toneless(s):
    s = unicodedata.normalize("NFD", s or "").lower()
    s = "".join(ch for ch in s if unicodedata.category(ch) != "Mn" or ch == "\u0308")
    return unicodedata.normalize("NFC", s).strip()


def same(a, b):
    return nfc(str(a or "")).strip().upper() == nfc(str(b or "")).strip().upper()


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    force, repair, dry = "--force" in sys.argv, "--repair" in sys.argv, "--dry-run" in sys.argv
    accept = "".join(a.split("=", 1)[1] for a in sys.argv if a.startswith("--accept="))
    if not args:
        sys.exit(__doc__)
    cards = load_cards(args)
    wb = load_workbook(XLSX)
    ws = wb["Stories"]
    col = {c.value: i for i, c in enumerate(ws[1])}
    rows = list(ws.iter_rows(min_row=2))
    by_char = defaultdict(list)
    by_id = {}
    for r in rows:
        by_char[r[col["char"]].value].append(r)
        by_id[r[col["id"]].value] = r[col["char"]].value

    # ---- group cards per character, resolve duplicates -----------------------------------
    per = defaultdict(list)
    for c in cards:
        per[c["char"]].append(c)
    rep = defaultdict(list)
    chosen = {}
    for ch, cs in per.items():
        if ch not in by_char:
            rep["character not in workbook (skipped)"].append(f"{ch} [{cs[0]['src']}]")
            continue
        if len(by_char[ch]) > 1:
            rep["character occurs more than once in workbook (skipped)"].append(ch)
            continue
        row = by_char[ch][0]
        row_id = row[col["id"]].value
        for c in cs:
            if c["id"] and by_id.get(c["id"], ch) != ch:
                rep["card id points at another character (id ignored)"].append(
                    f"{ch} [{c['src']}] id={c['id']}→{by_id.get(c['id'])}")
        uniq = []
        for c in cs:
            if not any(all(same(c["vals"][k], u["vals"][k]) for k in COLS) for u in uniq):
                uniq.append(c)
        if len(uniq) > 1:
            good = [c for c in uniq if c["id"] == row_id]
            if len(good) == 1:
                uniq = good
                rep["duplicate cards: kept the one with the matching id"].append(ch)
            else:
                rep["conflicting duplicate cards, none with matching id (skipped; decide manually)"].append(
                    f"{ch} [{', '.join(c['src'] for c in uniq)}]")
                continue
        c = uniq[0]
        dbpy = nfc(row[col["pinyin"]].value or "").strip()
        if dbpy and c["pinyin"]:
            if dbpy.lower() not in [p.lower() for p in c["pinyin"]]:
                if toneless(dbpy) in [toneless(p) for p in c["pinyin"]]:
                    rep["note: tone differs from DB (accepted)"].append(
                        f"{ch} db={dbpy} card={'/'.join(c['pinyin'])}")
                elif ch in accept:
                    rep["note: pinyin differs, accepted via --accept="].append(
                        f"{ch} db={dbpy} card={'/'.join(c['pinyin'])}")
                else:
                    rep["pinyin mismatch: card seems to describe another character (skipped)"].append(
                        f"{ch} [{c['src']}] db={dbpy} card={'/'.join(c['pinyin'])}")
                    continue
        chosen[ch] = (row, c)

    # ---- repair: clear cells holding another character's card text -------------------------
    cleared = 0
    if repair:
        text_owner = defaultdict(set)   # (col, normalised text) -> characters whose card has it
        for c in cards:
            for k in COLS:
                if c["vals"][k]:
                    text_owner[(k, nfc(c["vals"][k]).strip().upper())].add(c["char"])
        for r in rows:
            ch = r[col["char"]].value
            hit = False
            for k in COLS:
                v = r[col[k]].value
                if not v:
                    continue
                owners = text_owner.get((k, nfc(str(v)).strip().upper()))
                # short/common values (e.g. an HV shared by many characters) are only cleared
                # when this character has its own card to replace them
                if owners and ch not in owners and (ch in chosen or len(str(v)) >= 25):
                    rep["repair: cleared text that belongs to another character"].append(
                        f"{ch}.{k} (was card of {''.join(sorted(owners))})")
                    r[col[k]].value = None
                    cleared += 1
                    hit = True
            if hit:
                # the row was damaged: its short Hán-Việt belongs to the wrong card too
                v = r[col["HV_curated"]].value
                owners = text_owner.get(("HV_curated", nfc(str(v or "")).strip().upper()))
                if v and owners and ch not in owners:
                    rep["repair: cleared text that belongs to another character"].append(
                        f"{ch}.HV_curated (damaged row)")
                    r[col["HV_curated"]].value = None
                    cleared += 1
                r[col["status"]].value = "todo"

    # ---- fill ---------------------------------------------------------------------------
    filled = defaultdict(int)
    kept = []
    for ch, (row, c) in chosen.items():
        auto = str(row[col["notes"]].value or "").startswith("[auto-review]")
        for k in COLS:
            v = c["vals"][k]
            cell = row[col[k]]
            if not v:
                continue
            cur = cell.value
            if cur and not same(cur, v) and not force and not (k == "story_vi_edited" and auto):
                kept.append(f"{ch}.{k}")
                continue
            if not same(cur, v):
                filled[k] += 1
                cell.value = v
        row[col["status"]].value = "approved"
    if not dry:
        wb.save(XLSX)

    print(f"cards: {len(cards)}  characters: {len(per)}  merged: {len(chosen)}  "
          f"cleared: {cleared}  filled: {dict(filled)}  {'(DRY RUN)' if dry else ''}")
    if kept:
        print(f"kept existing text ({len(kept)}; use --force to overwrite): {kept[:15]}{' …' if len(kept) > 15 else ''}")
    for k, v in rep.items():
        print(f"\n{k}: {len(v)}")
        for s in v[:12]:
            print("   ", s)
        if len(v) > 12:
            print(f"    … +{len(v) - 12} more")
    out = ROOT / "curation" / "merge_report.txt"
    out.write_text("\n".join(f"{k}: {len(v)}\n" + "\n".join("  " + s for s in v) for k, v in rep.items()),
                   encoding="utf8")
    print(f"\nfull report: {out}")


if __name__ == "__main__":
    main()
