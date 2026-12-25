#!/usr/bin/env bash
# Build the Sinosphere web app and (optionally) deploy it to Firebase Hosting.
#   scripts/deploy_web.sh            # build only  -> app/build/web
#   scripts/deploy_web.sh --deploy   # build + firebase deploy (needs `firebase login` once)
set -euo pipefail
cd "$(dirname "$0")/.."

(cd app && flutter build web --release --no-web-resources-cdn)

# Compressed dictionary for the first-visit download; drop the 94 MB uncompressed asset copy
# (the web app never loads it when sinosphere.db.gz exists).
python3 pipeline/build_web_db.py app/build/web
rm -f app/build/web/assets/assets/sinosphere.db

du -sh app/build/web
if [[ "${1:-}" == "--deploy" ]]; then
  firebase deploy --only hosting
fi
