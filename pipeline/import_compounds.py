#!/usr/bin/env python3
"""Audited compound-word data  ->  app/assets/data/compound_curation.json

  python3 pipeline/import_compounds.py [--all]

Reads curation/sinosphere_compounds.xlsx. Only rows with status == approved are exported
(--all: every row that has any curated text). Per word:
  hv  <- HV_curated      en <- EN_curated      vi <- VI_curated (shown as the "VN:" line)
  py  <- pinyin_fix      ex <- Examples rows [{zh, py, en(en_edited|en), vi(vi_edited|vi)}]
The app applies this file to its local database once per `version` (see compound_curation_service.dart).
"""
import json, sys, hashlib, re, unicodedata
from pathlib import Path
from openpyxl import load_workbook

ROOT = Path(__file__).resolve().parent.parent
XLSX = ROOT / "curation" / "sinosphere_compounds.xlsx"
OUT = ROOT / "app" / "assets" / "data" / "compound_curation.json"
ALL = "--all" in sys.argv


def rows(ws):
    it = ws.iter_rows(values_only=True)
    h = next(it)
    for r in it:
        yield dict(zip(h, r))


_INI = "zh|ch|sh|b|p|m|f|d|t|n|l|g|k|h|j|q|x|r|z|c|s|y|w"
_FIN = ("iang|iong|uang|ueng|ang|eng|ing|ong|ian|iao|uai|uan|üan|van|ai|ao|an|ei|en|er|ia|ie|in|iu|"
        "ou|ua|uo|ui|un|ue|üe|ve|a|e|i|o|u|ü|v")
_SYL = re.compile(rf"(?:{_INI})(?:{_FIN})|a|o|e|ai|ei|ao|ou|an|en|ang|eng|er")   # zero-initial: only these


def _base(ch):
    d = unicodedata.normalize("NFD", ch)
    b = d[0].lower()
    return "ü" if b == "u" and "\u0308" in d else b


def split_pinyin(py, n, guide=None):
    """Split run-together pinyin ('nàyang') into n syllables ('nà yang'); None if it can't.
    Among valid splits, prefer the fewest vowel-initial syllables (jiàn guo, not jiàng uo)."""
    py = unicodedata.normalize("NFC", py.strip())
    if len(py.split()) == n:
        return " ".join(py.split())
    flat = re.sub(r"[\s'’\-]", "", py)
    # erhua: 一会儿 'yíhuìr' -> 'yí huì r' (DB convention: 儿 is its own 'r' syllable)
    if n > 1 and flat.lower().endswith("r") and not flat.lower().endswith(("er", "ēr", "ér", "ěr", "èr")):
        head = split_pinyin(flat[:-1], n - 1)
        if head:
            return head + " r"
    base = "".join(_base(c) for c in flat)
    if len(base) != len(flat):
        return None
    # Same letters as the DB pinyin (only tones differ)? Reuse the DB's syllable boundaries,
    # which resolve ambiguities like píng ān vs pín gān.
    if guide:
        g = [ "".join(_base(c) for c in t) for t in re.sub(r"u:", "ü", guide).split()]
        if len(g) == n and "".join(g).replace("ü", "u") == base.replace("ü", "u"):
            out, i = [], 0
            for t in g:
                out.append(flat[i:i + len(t)]); i += len(t)
            return " ".join(out)
    memo = {}
    def go(i, k):              # -> (cost, cuts) best split of base[i:] into k syllables
        if (i, k) in memo: return memo[(i, k)]
        best = None
        if i == len(base):
            best = (0, []) if k == 0 else None
        elif k > 0:
            for L in range(1, 7):
                if i + L <= len(base) and _SYL.fullmatch(base, i, i + L):
                    rest = go(i + L, k - 1)
                    if rest is not None:
                        c = rest[0] + (1 if i > 0 and base[i] in "aeiouü" else 0)
                        if best is None or c < best[0]:
                            best = (c, [(i, i + L)] + rest[1])
        memo[(i, k)] = best
        return best
    r = go(0, n)
    return " ".join(flat[a:b] for a, b in r[1]) if r else None


def s(v):
    return str(v).strip() if v not in (None, "") else ""


wb = load_workbook(XLSX, read_only=True, data_only=True)
words, skipped_empty, problems = {}, 0, []
for r in rows(wb["Compounds"]):
    st = s(r["status"]).lower()
    hv, en, vi, py = s(r["HV_curated"]).upper(), s(r["EN_curated"]), s(r["VI_curated"]), s(r["pinyin_fix"])
    if not (hv or en or vi or py):
        if st == "approved":
            skipped_empty += 1
        continue
    if st != "approved" and not ALL:
        continue
    # Always ship a pinyin for curated words (pinyin_fix, else the original DB pinyin), so clearing
    # a wrong pinyin_fix also restores installs that already applied the wrong one.
    py = py or s(r["pinyin"])
    if py and len(r["word"]) > 1:
        sp = split_pinyin(py, len(r["word"]), s(r["pinyin"]))
        if sp is None:
            problems.append(f"{r['word']}: pinyin {py!r} can't be split into {len(r['word'])} syllables - DB pinyin kept")
            py = ""
        else:
            py = sp
    d = {k: v for k, v in (("py", py), ("hv", hv), ("en", en), ("vi", vi)) if v}
    words[r["word"]] = d

n_ex = 0
by = {}
for r in rows(wb["Examples"]):
    w = r["word"]
    if w not in words or not s(r["zh"]):
        continue
    en, vi = s(r["en_edited"]) or s(r["en"]), s(r["vi_edited"]) or s(r["vi"])
    if w not in s(r["zh"]):
        problems.append(f"{w}: example lacks headword: {s(r['zh'])}")
        continue
    if "(Note" in en or "Lưu ý" in vi:
        problems.append(f"{w}: example has a note: {s(r['zh'])}")
        continue
    by.setdefault(w, []).append((r["n"], {"zh": s(r["zh"]), "py": s(r["pinyin"]), "en": en, **({"vi": vi} if vi else {})}))
for w, lst in by.items():
    words[w]["ex"] = [e for _, e in sorted(lst, key=lambda t: t[0] or 0)]
    n_ex += len(lst)

body = json.dumps(words, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
version = hashlib.sha1(body.encode("utf8")).hexdigest()[:10]
OUT.write_text(json.dumps({"version": version, "words": words}, ensure_ascii=False, separators=(",", ":")), encoding="utf8")
OUT.with_suffix(".version").write_text(version, encoding="utf8")   # tiny file the app checks on launch
print(f"words={len(words)} examples={n_ex} version={version} size={OUT.stat().st_size/1024:.0f} KB -> {OUT.relative_to(ROOT)}")
if skipped_empty: print(f"note: {skipped_empty} approved rows have no curated text (skipped)")
for p in problems[:15]: print("  skipped example:", p)
if len(problems) > 15: print(f"  ... {len(problems)-15} more")
