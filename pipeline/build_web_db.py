#!/usr/bin/env python3
"""Build the web copy of the dictionary: app/build/web/sinosphere.db.gz

  python3 pipeline/build_web_db.py [OUT_DIR]   (default: app/build/web)

Copies app/assets/sinosphere.db, drops indexes that duplicate a UNIQUE/PRIMARY KEY index
(the query planner uses those instead), VACUUMs and gzips it. The web app downloads this
file once on the first visit (lib/core/database/connection/web.dart). The Android DB is untouched.
"""
import gzip, shutil, sqlite3, sys, tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "app" / "assets" / "sinosphere.db"
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "app" / "build" / "web"
REDUNDANT = [
    "idx_wc_word",           # = prefix of word_characters PRIMARY KEY (word_id, ...)
    "idx_words_simplified",  # = compound_words.simplified UNIQUE
    "idx_chars_symbol",      # = characters.symbol UNIQUE
    "idx_comps_symbol",      # = components.symbol UNIQUE
]

with tempfile.TemporaryDirectory() as td:
    tmp = Path(td) / "web.db"
    shutil.copy(SRC, tmp)
    con = sqlite3.connect(tmp)
    for ix in REDUNDANT:
        con.execute(f"DROP INDEX IF EXISTS {ix}")
    con.commit()
    con.execute("VACUUM")
    con.close()
    OUT.mkdir(parents=True, exist_ok=True)
    dst = OUT / "sinosphere.db.gz"
    with open(tmp, "rb") as f, gzip.open(dst, "wb", compresslevel=9) as g:
        shutil.copyfileobj(f, g, 1 << 20)
    print(f"{SRC.stat().st_size/1048576:.0f} MB -> {tmp.stat().st_size/1048576:.0f} MB -> "
          f"{dst.stat().st_size/1048576:.1f} MB gz  ({dst})")
