"""
Sinosphere — export data for manual curation.

Builds curation/sinosphere_curation.xlsx (+ curation/images/) from the shipped DB
(app/assets/sinosphere.db) and pictograph_samples/. The workbook is the source of
truth for curated content; pipeline/import_curation.py turns it into app assets.

Re-running is SAFE: cells you edited (every column in EDITABLE below) are carried
over from the existing workbook by row key, and are never overwritten.

Run:
    python3 pipeline/export_curation.py
"""

import csv
import re
import shutil
import sqlite3
import unicodedata
from pathlib import Path

from openpyxl import Workbook, load_workbook
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.datavalidation import DataValidation

ROOT = Path(__file__).resolve().parent.parent
DB = ROOT / "app" / "assets" / "sinosphere.db"
SAMPLES = ROOT / "pictograph_samples"
OUT_DIR = ROOT / "curation"
IMG_DIR = OUT_DIR / "images"
XLSX = OUT_DIR / "sinosphere_curation.xlsx"

STATUS = ["todo", "draft", "approved"]
KIND = ["mnemonic", "etymological"]
TYPES = ["semantic", "phonetic", "iconic"]

# Columns a human edits (kept across re-exports). Everything else is regenerated.
EDITABLE = {
    "Components": ["HV_curated", "EN_curated", "VI_curated", "sound_note_vi",
                   "sound_note_en", "status", "notes"],
    "Stories": ["EN_def_curated", "VI_def_curated", "HV_curated", "pinyin_curated", "story_vi_edited", "story_en", "story_en_edited", "story_kind",
                "status", "notes"],
    "PartTypes": ["type_confirmed", "notes"],
    "Images": ["file_name", "status", "notes"],
}
KEY = {"Components": "id", "Stories": "id", "PartTypes": "key", "Images": "symbol"}

HEAD_FILL = PatternFill("solid", fgColor="1F2937")
EDIT_FILL = PatternFill("solid", fgColor="FEF3C7")   # amber = you edit these
HEAD_FONT = Font(bold=True, color="FFFFFF")


# ── Auto-drafted Hán-Việt readings (my best knowledge; REVIEW before trusting) ──
# Missing radical forms + conflicts between components/characters tables.
HV_DRAFT_RADICALS = ("氵:THỦY 艹:THẢO 扌:THỦ 钅:KIM 釒:KIM 忄:TÂM 阝:ẤP/PHỤ 讠:NGÔN 纟:MỊCH 糹:MỊCH "
    "辶:SƯỚC 犭:KHUYỂN 刂:ĐAO 衤:Y 礻:THỊ 飠:THỰC 饣:THỰC 罒:VÕNG 灬:HỎA 㔾:TIẾT 丬:TƯỜNG "
    "冋:QUYNH 耂:LÃO 歺:NGẠT")
HV_DRAFT_CONFLICTS = ("尸:THI 里:LÝ 比:TỈ 二:NHỊ 乃:NÃI 山:SƠN 主:CHỦ 女:NỮ 尔:NHĨ 百:BÁCH 矣:HĨ 喜:HỈ "
    "任:NHIỆM 束:THÚC 乘:THỪA 矢:THỈ 艺:NGHỆ 未:VỊ 永:VĨNH 夷:DI 拉:LẠP 拍:PHÁCH 帝:ĐẾ 苗:MIÊU "
    "勒:LẶC 朝:TRIỀU 页:HIỆT 燕:YẾN 敢:CẢM 丹:ĐAN 斥:XÍCH 羽:VŨ 涂:ĐỒ 予:DƯ 沙:SA 辱:NHỤC "
    "累:LŨY 死:TỬ 昆:CÔN 邦:BANG 复:PHỤC 季:QUÝ 盈:DOANH 畜:SÚC 角:GIÁC 署:THỰ 庄:TRANG "
    "函:HÀM 盆:BỒN 守:THỦ 否:PHỦ 愈:DŨ 炭:THÁN 悉:TẤT 致:TRÍ 遣:KHIỂN 磨:MA 窒:TRẤT "
    "刺:THÍCH 疏:SƠ 剪:TIỄN 沃:ỐC 沐:MỘC 沾:TRIÊM")
HV_UNSURE = set("比任朝累刺页阝礻冋")   # more than one accepted reading — check these first
HV_NONE = {"丢": "modern character, no standard Hán-Việt reading"}
HV_DRAFT = {}
for chunk in (HV_DRAFT_RADICALS + " " + HV_DRAFT_CONFLICTS).split():
    k, v = chunk.split(":")
    HV_DRAFT[k] = v


# Auto-drafted short captions (VI / EN) for tiles; file lines: "<symbol> <vi> / <en>"
MEANING_DRAFT = {}
_mf = Path(__file__).with_name("curation_drafts_meanings.txt")
if _mf.exists():
    for _line in _mf.read_text(encoding="utf8").splitlines():
        if _line.strip():
            _sym, _rest = _line.split(" ", 1)
            _vi, _en = _rest.split(" / ", 1)
            MEANING_DRAFT[_sym] = (_vi.strip(), _en.strip())

def strip_tone(s: str) -> str:
    s = unicodedata.normalize("NFD", s.lower())
    s = "".join(c for c in s if unicodedata.category(c) != "Mn")
    return s.replace("ü", "u").replace("đ", "d").strip()


def cp_name(sym: str) -> str:
    return "u" + "_".join(f"{ord(c):x}" for c in sym) + "_" + sym


def load_existing():
    """sheet -> key -> {editable col: value} from a previous export."""
    kept = {}
    if not XLSX.exists():
        return kept
    wb = load_workbook(XLSX, data_only=True)
    for ws in wb:
        rows = list(ws.iter_rows(values_only=True))
        if not rows or ws.title not in EDITABLE:
            continue
        head = list(rows[0])
        if KEY[ws.title] not in head:
            continue
        ki = head.index(KEY[ws.title])
        cols = {c: head.index(c) for c in EDITABLE[ws.title] if c in head}
        d = {}
        for r in rows[1:]:
            vals = {c: r[i] for c, i in cols.items()
                    if r[i] not in (None, "") and not (c == "status" and r[i] == "todo")}
            if vals and r[ki] is not None:
                d[str(r[ki])] = vals
        kept[ws.title] = d
    return kept


def extract_placeholder_icons():
    """Pull the inline <symbol> icons out of the prototype as individual SVGs."""
    out = {}
    proto = SAMPLES / "prototype.html"
    if not proto.exists():
        return out
    html = proto.read_text(encoding="utf8")
    for m in re.finditer(r'<symbol id="i(.)" viewBox="([^"]+)">(.*?)</symbol>', html, re.S):
        sym, vb, body = m.groups()
        out[sym] = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb}" '
                    f'width="256" height="256">{body}</svg>')
    return out


def write_sheet(wb, title, headers, rows, kept, widths, validations=()):
    ws = wb.create_sheet(title)
    ws.append(headers)
    edit_cols = set(EDITABLE[title])
    ki = headers.index(KEY[title])
    for r in rows:
        r = list(r)
        prev = kept.get(title, {}).get(str(r[ki]), {})
        for c, v in prev.items():
            r[headers.index(c)] = v
        ws.append(r)
    for i, h in enumerate(headers, 1):
        cell = ws.cell(row=1, column=i)
        cell.fill, cell.font = HEAD_FILL, HEAD_FONT
        cell.alignment = Alignment(wrap_text=True, vertical="center")
        ws.column_dimensions[get_column_letter(i)].width = widths.get(h, 14)
        if h in edit_cols:
            for rr in range(2, ws.max_row + 1):
                ws.cell(row=rr, column=i).fill = EDIT_FILL
    ws.freeze_panes = "C2"
    ws.auto_filter.ref = ws.dimensions
    for col, options in validations:
        if col not in headers or ws.max_row < 2:
            continue
        letter = get_column_letter(headers.index(col) + 1)
        dv = DataValidation(type="list", formula1='"' + ",".join(options) + '"',
                            allow_blank=True)
        ws.add_data_validation(dv)
        dv.add(f"{letter}2:{letter}{ws.max_row}")
    return ws


def main():
    OUT_DIR.mkdir(exist_ok=True)
    IMG_DIR.mkdir(exist_ok=True)
    (IMG_DIR / "incoming").mkdir(exist_ok=True)
    kept = load_existing()

    # ── seed: illustration set ────────────────────────────────────────────────
    seed = {}
    with open(SAMPLES / "components_to_illustrate.csv", encoding="utf8") as f:
        for r in csv.DictReader(f):
            seed[r["symbol"]] = r
    priority = set(seed)
    variant_of = {}
    for sym, r in seed.items():
        for v in re.split(r"[ ,/]+", r.get("variants") or ""):
            v = v.strip()
            if v and v != sym:
                priority.add(v)
                variant_of[v] = sym
    style = (SAMPLES / "style_block.txt").read_text(encoding="utf8").replace("\n", " ").strip()

    # ── images folder ─────────────────────────────────────────────────────────
    icon_file, icon_note = {}, {}
    for svg in (SAMPLES / "cards").glob("*.svg"):
        name = cp_name(svg.stem) + ".svg"
        shutil.copy(svg, IMG_DIR / name)
        icon_file[svg.stem], icon_note[svg.stem] = name, "final-style sample card"
    for sym, svg in extract_placeholder_icons().items():
        if sym in icon_file:
            continue
        name = cp_name(sym) + ".svg"
        (IMG_DIR / name).write_text(svg, encoding="utf8")
        icon_file[sym], icon_note[sym] = name, "placeholder from prototype (redraw)"

    con = sqlite3.connect(DB)
    con.row_factory = sqlite3.Row

    # ── Components ────────────────────────────────────────────────────────────
    usage = {r["component_id"]: r["n"] for r in con.execute(
        "SELECT component_id, COUNT(*) n FROM character_components GROUP BY component_id")}
    comps = list(con.execute(
        """SELECT k.id, k.symbol, k.pinyin, k.han_viet, k.english_def,
                  (SELECT c.han_viet FROM characters c
                    WHERE c.symbol = k.symbol AND c.han_viet != '' LIMIT 1) AS char_hv
           FROM components k"""))
    comps.sort(key=lambda r: (r["symbol"] not in priority, -usage.get(r["id"], 0)))
    comp_rows = []
    for r in comps:
        s = r["symbol"]
        pr = "Y" if s in priority else ""
        draft_hv, draft_note = "", ""
        d_vi, d_en = MEANING_DRAFT.get(s, ("", ""))
        if s in HV_DRAFT:
            draft_hv = HV_DRAFT[s]
            what = "no reading in DB" if not (r["han_viet"] or r["char_hv"]) else \
                f'tables disagree (characters={r["char_hv"]}, components={r["han_viet"]})'
            draft_note = f"[auto-draft HV] {what}" + (" — UNSURE: several accepted readings" if s in HV_UNSURE else "")
        elif s in HV_NONE:
            draft_note = f"[auto-draft HV] {HV_NONE[s]}"
        note = f"variant of {variant_of[s]}" if s in variant_of else ""
        if d_vi:
            draft_note = (draft_note + "; " if draft_note else "") + "[auto-draft meaning]"
        if draft_note:
            note = (note + "; " if note else "") + draft_note
        # The two tables disagree for 65 symbols and NEITHER is reliably right
        # (女: characters NỮ correct / components NỮA wrong; 山: characters SAN wrong /
        # components SƠN correct). HV_db shows the characters-table reading (what the
        # component's own Dict card displays); every conflict is flagged for human review.
        hv_db = r["char_hv"] or r["han_viet"] or ""
        if r["char_hv"] and r["han_viet"] and r["char_hv"] != r["han_viet"]:
            hv_src = f'CONFLICT (components table: {r["han_viet"]})'
        else:
            hv_src = "characters" if r["char_hv"] else ("components" if r["han_viet"] else "")
        comp_rows.append([
            r["id"], s, pr, r["pinyin"], hv_db, hv_src, draft_hv, r["english_def"], d_en, d_vi,
            "", "", usage.get(r["id"], 0), icon_file.get(s, ""),
            ("placeholder" if "placeholder" in icon_note.get(s, "") else
             "sample" if s in icon_file else ("todo" if pr else "")),
            "draft" if (draft_hv or d_vi) else ("todo" if pr else ""), note])
    comp_headers = ["id", "symbol", "priority", "pinyin", "HV_db", "HV_src", "HV_curated",
                    "EN_db", "EN_curated", "VI_curated", "sound_note_vi", "sound_note_en",
                    "used_by_chars", "icon_file", "icon_status", "status", "notes"]
    # icon_status is informational (regenerated); notes editable
    comp_headers_final = comp_headers

    # ── Stories + PartTypes ───────────────────────────────────────────────────
    parts = {}
    for r in con.execute("""
        SELECT cc.character_id cid, cc.component_type t, cc.position pos,
               k.id kid, k.symbol ksym, k.pinyin kpy
        FROM character_components cc JOIN components k ON k.id = cc.component_id
        ORDER BY cc.character_id, cc.position"""):
        parts.setdefault(r["cid"], []).append(r)

    story_rows, type_rows = [], []
    chars = con.execute("""SELECT id, symbol, pinyin, han_viet, english_def, decomposition, radical,
                           etymology_story FROM characters ORDER BY symbol""")
    for c in chars:
        ps = parts.get(c["id"], [])
        uses_priority = any(p["ksym"] in priority for p in ps)
        story = c["etymology_story"] or ""
        if not story and not uses_priority:
            continue
        phon_mentioned = [p["ksym"] for p in ps
                          if p["t"] == "phonetic" and p["ksym"] in story]
        kind_sug = flag = ""
        if phon_mentioned:
            kind_sug = "mnemonic"
            if any(k in priority for k in phon_mentioned):   # strip will show a picture for the sound part
                flag = "story explains sound part as meaning: " + " ".join(phon_mentioned)
        if "？" in (c["decomposition"] or ""):
            q = "unknown part (？) in decomposition – story guessed from visible parts; review/rewrite or clear"
            flag = f"{flag}; {q}" if flag else q
        parts_txt = "  ".join(f'{p["ksym"]}:{(p["t"] or "?")[:3]}' for p in ps)
        story_rows.append([c["id"], c["symbol"], c["pinyin"], c["han_viet"],
                           c["english_def"], "", "", "", "", c["decomposition"] or "", parts_txt,
                           story, "", "", "", "", kind_sug, flag, "todo" if flag else "", ""])
        if uses_priority:
            cpy = strip_tone(c["pinyin"])
            for p in ps:
                cur = p["t"] or ""
                sug, why = "", ""
                if cur == "semantic" and strip_tone(p["kpy"]) == cpy and p["ksym"] != (c["radical"] or ""):
                    sug, why = "phonetic", "component pinyin equals character pinyin (ignoring tone)"
                type_rows.append([f'{c["id"]}|{p["kid"]}', c["symbol"], c["pinyin"],
                                  p["ksym"], p["kpy"], cur, sug, why, "", ""])

    story_headers = ["id", "char", "pinyin", "HV", "english_def", "EN_def_curated", "VI_def_curated", "HV_curated", "pinyin_curated", "decomposition",
                     "parts (type)", "story_vi", "story_vi_edited", "story_en",
                     "story_en_edited", "story_kind", "kind_suggested", "flag", "status", "notes"]
    type_headers = ["key", "char", "char_pinyin", "component", "comp_pinyin",
                    "type_current", "type_suggested", "reason", "type_confirmed", "notes"]

    # ── Images ────────────────────────────────────────────────────────────────
    img_rows = []
    for sym, r in seed.items():
        subj = r["subject_line"]
        img_rows.append([sym, r["pinyin"], r["han_viet"], r["english"], r["category"],
                         int(r["used_by_chars"] or 0), subj,
                         f"{style}\n\nSubject: {subj}.",
                         icon_file.get(sym, ""),
                         "sample" if sym in icon_file and "sample" in icon_note[sym]
                         else ("draft" if sym in icon_file else "todo"),
                         icon_note.get(sym, "")])
    img_headers = ["symbol", "pinyin", "HV", "english", "category", "used_by_chars",
                   "subject_line", "generation_prompt", "file_name", "status", "notes"]

    # ── write workbook ────────────────────────────────────────────────────────
    wb = Workbook()
    wb.remove(wb.active)
    readme = wb.create_sheet("README")
    for line in [
        "Sinosphere curation workbook — edit the AMBER columns only.",
        "",
        "Components  : Hán-Việt, Vietnamese + English short meanings, sound notes. priority=Y rows are the illustration set (first).",
        "Stories     : memory trick / etymology story. story_vi_edited and story_en_edited win over the DB text. Leave blank to keep the DB text.",
        "PartTypes   : confirm whether each part is semantic / phonetic / iconic (type_confirmed). Suggestions are heuristics, not truth.",
        "Images      : subject + generation prompt per component. Put replacement art in curation/images/incoming/<symbol>.svg|png and set status.",
        "",
        "Empty edited cells mean 'no override'. Any non-empty amber cell is imported; status (todo / draft / approved) is only for your own tracking.",
        "Re-running pipeline/export_curation.py keeps everything you typed (matched by id/key).",
        "Then run pipeline/import_curation.py to regenerate the app's JSON assets.",
    ]:
        readme.append([line])
    readme.column_dimensions["A"].width = 140

    write_sheet(wb, "Components", comp_headers_final, comp_rows, kept,
                {"id": 10, "symbol": 8, "HV_db": 12, "HV_curated": 14, "EN_db": 34,
                 "EN_curated": 28, "VI_curated": 28, "sound_note_vi": 30,
                 "sound_note_en": 30, "icon_file": 26, "notes": 28},
                [("status", STATUS)])
    write_sheet(wb, "Stories", story_headers, story_rows, kept,
                {"char": 6, "english_def": 28, "EN_def_curated": 28, "VI_def_curated": 28, "HV_curated": 16, "pinyin_curated": 18, "decomposition": 12, "parts (type)": 22,
                 "story_vi": 60, "story_vi_edited": 50, "story_en": 50,
                 "story_en_edited": 50, "flag": 36, "notes": 24},
                [("status", STATUS), ("story_kind", KIND)])
    write_sheet(wb, "PartTypes", type_headers, type_rows, kept,
                {"key": 14, "reason": 44, "type_confirmed": 14, "notes": 24},
                [("type_confirmed", TYPES)])
    ws = write_sheet(wb, "Images", img_headers, img_rows, kept,
                     {"symbol": 8, "english": 24, "subject_line": 48,
                      "generation_prompt": 60, "file_name": 28, "notes": 28},
                     [("status", ["todo", "draft", "sample", "approved"])])
    fi = img_headers.index("file_name") + 1
    for rr in range(2, ws.max_row + 1):
        v = ws.cell(row=rr, column=fi).value
        if v:
            ws.cell(row=rr, column=fi).hyperlink = f"images/{v}"
    for r in ws.iter_rows(min_row=2):
        r[img_headers.index("generation_prompt")].alignment = Alignment(wrap_text=True, vertical="top")

    wb.save(XLSX)

    # ── contact sheet for eyeballing ──────────────────────────────────────────
    cells = []
    for sym, r in seed.items():
        f = icon_file.get(sym)
        pic = (f'<img src="images/{f}" width="110" height="110">' if f
               else '<div class="ph">?</div>')
        cells.append(f'<div class="c">{pic}<b>{sym}</b><small>{r["english"].split(";")[0][:24]}</small></div>')
    (OUT_DIR / "contact_sheet.html").write_text(
        '<meta charset="utf8"><style>body{font-family:sans-serif;background:#fff;display:flex;'
        'flex-wrap:wrap;gap:10px;padding:16px}.c{width:130px;text-align:center;border:1px solid #e5e7eb;'
        'border-radius:12px;padding:8px}.c b{display:block;font-size:22px}.c small{color:#6b7280;font-size:10px}'
        '.ph{height:110px;line-height:110px;font-size:40px;color:#d1d5db;background:#f9fafb;'
        'border-radius:8px}</style>' + "".join(cells), encoding="utf8")

    print(f"Components : {len(comp_rows)} rows ({len(priority)} priority)")
    print(f"Stories    : {len(story_rows)} rows ({sum(1 for r in story_rows if r[13])} flagged)")
    print(f"PartTypes  : {len(type_rows)} rows ({sum(1 for r in type_rows if r[6])} suggestions)")
    print(f"Images     : {len(img_rows)} rows ({len(icon_file)} files in curation/images)")
    print(f"Wrote {XLSX}")


if __name__ == "__main__":
    main()
