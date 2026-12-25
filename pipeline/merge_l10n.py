"""
Merge lib/l10n/parts/*.json into app/lib/l10n/app_en.arb + app_vi.arb.

Part format (one file per feature area):
  { "someKey": {"en": "Hello {name}", "vi": "Xin chào {name}", "ph": {"name": "String"}} }
`ph` (placeholders, name -> Dart type) is required iff the string uses {name}.

Run:  python3 pipeline/merge_l10n.py && (cd app && flutter gen-l10n)
Never edit app_en.arb / app_vi.arb by hand — they are generated from the parts.
"""
import json
import re
import sys
from pathlib import Path

L10N = Path(__file__).resolve().parent.parent / "app" / "lib" / "l10n"
KEY_RE = re.compile(r"^[a-z][A-Za-z0-9]*$")
PH_RE = re.compile(r"\{(\w+)\}")


def main():
    merged, origin, errors = {}, {}, []
    for part in sorted((L10N / "parts").glob("*.json")):
        data = json.loads(part.read_text(encoding="utf8"))
        for k, v in data.items():
            if not KEY_RE.match(k):
                errors.append(f"{part.name}: bad key '{k}' (use lowerCamelCase)")
            if k in merged:
                errors.append(f"duplicate key '{k}' in {part.name} and {origin[k]}")
            if "en" not in v or "vi" not in v:
                errors.append(f"{part.name}:{k} needs both en and vi")
                continue
            ph_en, ph_vi = set(PH_RE.findall(v["en"])), set(PH_RE.findall(v["vi"]))
            declared = set(v.get("ph", {}))
            if not (ph_en == ph_vi == declared):
                errors.append(f"{part.name}:{k} placeholders differ en={ph_en} vi={ph_vi} ph={declared}")
            merged[k], origin[k] = v, part.name
    if errors:
        print("\n".join(errors))
        sys.exit(1)
    for lang in ("en", "vi"):
        out = {"@@locale": lang}
        for k in sorted(merged):
            v = merged[k]
            out[k] = v[lang]
            if lang == "en" and v.get("ph"):
                out[f"@{k}"] = {"placeholders": {n: {"type": t} for n, t in v["ph"].items()}}
        (L10N / f"app_{lang}.arb").write_text(
            json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"merged {len(merged)} keys from {len(set(origin.values()))} parts")


if __name__ == "__main__":
    main()
