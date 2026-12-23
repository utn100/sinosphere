"""
Export compound words (+ their example sentences) for manual audit / Vietnamese curation.

Writes curation/sinosphere_compounds.xlsx:
  Compounds : one row per word in scope (HSK-tagged OR frequency_rank <= 10000)
  Examples  : the example sentences of those words (zh / pinyin / English / Vietnamese)
Auto checks (columns, never edited by you):
  HV_from_chars / HV_check : word Hán-Việt vs the per-character Hán-Việt (curated reading
                             from sinosphere_curation.xlsx first, else the DB's)
  flag                     : definition looks like a dictionary cross-reference
                             (variant of / see / CL: / surname / abbr.)
Amber columns are yours (kept by row key on re-export): EN_curated, VI_curated, HV_curated,
note_vi, status, notes (Compounds); en_edited, vi, vi_edited, status, notes (Examples).

Run:  python3 pipeline/export_compounds.py
"""
import json
import re
import sqlite3
import unicodedata
from pathlib import Path

from openpyxl import Workbook, load_workbook
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.datavalidation import DataValidation

ROOT = Path(__file__).resolve().parent.parent
DB = ROOT / "app" / "assets" / "sinosphere.db"
CHAR_XLSX = ROOT / "curation" / "sinosphere_curation.xlsx"
OUT = ROOT / "curation" / "sinosphere_compounds.xlsx"
MAX_FREQ = 10000
STATUS = ["todo", "draft", "approved"]

EDIT = {
    "Compounds": ["EN_curated", "VI_curated", "HV_curated", "note_vi", "status", "notes"],
    "Examples": ["en_edited", "vi", "vi_edited", "status", "notes"],
}
KEY = {"Compounds": "id", "Examples": "key"}
HEAD_FILL = PatternFill("solid", fgColor="1F2937")
EDIT_FILL = PatternFill("solid", fgColor="FEF3C7")
HEAD_FONT = Font(bold=True, color="FFFFFF")
XREF = re.compile(r"\b(variant of|old variant|see |see also|CL:|surname|abbr\.|abbreviation of|used in|erhua|Taiwan pr\.)", re.I)


def nfc(s):
    return unicodedata.normalize("NFC", s or "")


# old-style tone placement (hoà, thuý) -> modern (hòa, thúy) so spelling alone never counts as "differs"
_OLD = {"OÀ": "ÒA", "OÁ": "ÓA", "OẢ": "ỎA", "OÃ": "ÕA", "OẠ": "ỌA",
        "OÈ": "ÒE", "OÉ": "ÓE", "OẺ": "ỎE", "OẼ": "ÕE", "OẸ": "ỌE",
        "UÝ": "ÚY", "UỲ": "ÙY", "UỶ": "ỦY", "UỸ": "ŨY", "UỴ": "ỤY"}


def norm_hv(s):
    s = nfc(s).strip().upper()
    for old, new in _OLD.items():
        s = s.replace(old, new)
    return s


_UMLAUT = {"u:": "ü", "ū:": "ǖ", "ú:": "ǘ", "ǔ:": "ǚ", "ù:": "ǜ", "U:": "Ü"}


def fix_pinyin(p):
    """DB stores ü as 'u:' (nǔ: -> nǚ). Returns the repaired string, or '' if nothing to fix."""
    q = p
    for old, new in _UMLAUT.items():
        q = q.replace(old, new)
    return q if q != p else ""


def readings(s):
    return {norm_hv(p) for p in re.split(r"\s*[,/;]\s*", s or "") if p.strip()}


def load_kept():
    kept = {}
    if not OUT.exists():
        return kept
    wb = load_workbook(OUT, data_only=True)
    for ws in wb:
        if ws.title not in EDIT:
            continue
        rows = list(ws.iter_rows(values_only=True))
        head = list(rows[0])
        ki = head.index(KEY[ws.title])
        cols = {c: head.index(c) for c in EDIT[ws.title] if c in head}
        d = {}
        for r in rows[1:]:
            vals = {c: r[i] for c, i in cols.items() if r[i] not in (None, "") and not (c == "status" and r[i] == "todo")}
            if vals:
                d[str(r[ki])] = vals
        kept[ws.title] = d
    return kept


def write_sheet(wb, title, headers, rows, kept, widths, validations=()):
    ws = wb.create_sheet(title)
    ws.append(headers)
    ki = headers.index(KEY[title])
    hidx = {h: i for i, h in enumerate(headers)}
    for r in rows:
        r = list(r)
        for c, v in kept.get(title, {}).get(str(r[ki]), {}).items():
            r[hidx[c]] = v
        ws.append(r)
    for i, h in enumerate(headers, 1):
        cell = ws.cell(row=1, column=i)
        cell.fill, cell.font = HEAD_FILL, HEAD_FONT
        cell.alignment = Alignment(wrap_text=True, vertical="center")
        ws.column_dimensions[get_column_letter(i)].width = widths.get(h, 14)
        if h in EDIT[title]:
            for rr in range(2, ws.max_row + 1):
                ws.cell(row=rr, column=i).fill = EDIT_FILL
    ws.freeze_panes = "C2"
    ws.auto_filter.ref = ws.dimensions
    for col, options in validations:
        letter = get_column_letter(headers.index(col) + 1)
        dv = DataValidation(type="list", formula1='"' + ",".join(options) + '"', allow_blank=True)
        ws.add_data_validation(dv)
        dv.add(f"{letter}2:{letter}{ws.max_row}")


def main():
    con = sqlite3.connect(DB)
    # per-character Hán-Việt: a reviewed reading (workbook HV_curated) REPLACES the DB's
    hv = {s: readings(h) for s, h in con.execute("select symbol, han_viet from characters")}
    if CHAR_XLSX.exists():
        ws = load_workbook(CHAR_XLSX, read_only=True)["Stories"]
        rows = list(ws.iter_rows(values_only=True))
        h = rows[0]
        ci, vi = h.index("char"), h.index("HV_curated")
        for r in rows[1:]:
            if r[vi]:
                hv[r[ci]] = readings(r[vi])        # reviewed reading replaces the DB's
    kept = load_kept()

    words = con.execute(
        """SELECT id, simplified, traditional, pinyin, hangul, han_viet, han_viet_resonance,
                  english_def, hsk_level, frequency_rank, topic_tag, example_sentence
           FROM compound_words
           WHERE length(simplified) > 1 AND (hsk_level IS NOT NULL OR frequency_rank <= ?)
           ORDER BY COALESCE(hsk_level, 99), COALESCE(frequency_rank, 999999), simplified""",
        (MAX_FREQ,)).fetchall()

    comp_rows, ex_rows = [], []
    nflag = nhv = 0
    for (wid, simp, trad, py, hangul, whv, res, edef, hsk, freq, topic, exs) in words:
        toks = [t for t in re.split(r"\s+", nfc(whv).strip()) if t]
        from_chars = []
        for ch in simp:
            r = sorted(hv.get(ch, []))
            from_chars.append("/".join(r) if r else "?")
        check = ""
        if len(toks) == len(simp):
            bad = [i for i, t in enumerate(toks) if norm_hv(t) not in hv.get(simp[i], {norm_hv(t)})]
            check = "differs: " + " ".join(simp[i] for i in bad) if bad else "ok"
        else:
            check = "token count ≠ chars"
        flag = "xref/definition style" if XREF.search(edef or "") else ""
        nflag += bool(flag)
        nhv += check not in ("ok",)
        comp_rows.append([wid, simp, trad if trad != simp else "", py, fix_pinyin(py), hangul or "", hsk, freq, res, topic or "",
                          whv, " ".join(from_chars), check, edef, flag,
                          "", "", "", "", "", ""])
        if exs:
            try:
                lst = json.loads(exs)
            except Exception:
                lst = []
            for i, e in enumerate(lst, 1):
                ex_rows.append([f"{wid}|{i}", simp, i, e.get("zh", ""), e.get("py", ""), e.get("en", ""),
                                "", "", "", "", ""])

    c_head = ["id", "word", "traditional", "pinyin", "pinyin_fix", "hangul", "hsk", "freq_rank", "resonance", "topic",
              "HV_db", "HV_from_chars", "HV_check", "english_def", "flag",
              "EN_curated", "VI_curated", "HV_curated", "note_vi", "status", "notes"]
    e_head = ["key", "word", "n", "zh", "pinyin", "en", "en_edited", "vi", "vi_edited", "status", "notes"]
    wb = Workbook()
    wb.remove(wb.active)
    rd = wb.create_sheet("README")
    for line in [
        "Sinosphere compound-word curation — edit the AMBER columns only.",
        f"Scope: words with an HSK level OR frequency_rank <= {MAX_FREQ} ({len(comp_rows)} words, {len(ex_rows)} example sentences).",
        "",
        "Compounds : EN_curated / VI_curated = corrected English and Vietnamese definition; HV_curated = Hán-Việt of the word (e.g. DIỄN XUẤT);",
        "            note_vi = optional Vietnamese usage note (Hán-Việt nuance, false friends).",
        "            HV_check compares the word's Hán-Việt with each character's Hán-Việt: 'differs: 齐' lists the characters to look at (often a wrong reading in the DB).",
        "            pinyin_fix = the DB pinyin with its 'u:' (ü) encoding repaired, e.g. nǔ: -> nǚ (blank = pinyin is fine / unchecked). Wrong tones or typos (jìu) are not detected.",
        "            flag = the English definition is a dictionary cross-reference (variant of / see / CL: / surname) — worth rewriting.",
        "Examples  : vi = Vietnamese translation of the sentence; vi_edited = your fix; en_edited = corrected English.",
        "",
        "Empty edited cells mean 'no override'. status (todo / draft / approved) is only for your own tracking.",
        "Re-running pipeline/export_compounds.py keeps everything you typed (matched by id / key).",
    ]:
        rd.append([line])
    rd.column_dimensions["A"].width = 150
    write_sheet(wb, "Compounds", c_head, comp_rows, kept,
                {"word": 10, "pinyin": 14, "pinyin_fix": 14, "HV_db": 18, "HV_from_chars": 20, "HV_check": 16, "english_def": 40,
                 "flag": 12, "EN_curated": 30, "VI_curated": 30, "HV_curated": 18, "note_vi": 28},
                [("status", STATUS)])
    write_sheet(wb, "Examples", e_head, ex_rows, kept,
                {"key": 16, "word": 8, "n": 4, "zh": 28, "pinyin": 34, "en": 38, "en_edited": 30,
                 "vi": 38, "vi_edited": 30},
                [("status", STATUS)])
    wb.save(OUT)
    print(f"Compounds: {len(comp_rows)}  (xref-style definitions: {nflag}; HV not 'ok': {nhv})")
    print(f"Examples : {len(ex_rows)}")
    print("Wrote", OUT)


if __name__ == "__main__":
    main()
