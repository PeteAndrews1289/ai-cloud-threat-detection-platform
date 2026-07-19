#!/usr/bin/env bash
set -euo pipefail

python3 - <<'PY'
from pathlib import Path
from xml.etree import ElementTree

ElementTree.parse(Path("docs/images/cloudtrail-splunk-evidence.svg"))
PY

if find . -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \) -print -quit | grep -q .; then
  echo 'Raster screenshots are not allowed in this sanitized evidence branch.' >&2
  exit 1
fi

if git grep -nE 'AKIA[0-9A-Z]{16}|(^|[^0-9])[0-9]{12}([^0-9]|$)' -- ':!scripts/validate_portfolio.sh'; then
  echo 'Potential AWS credential identifier or account ID found.' >&2
  exit 1
fi

test "$(grep -c '^## ' detections/detection-queries.md)" -ge 7
test -f docs/evidence-and-limitations.md

echo 'Portfolio evidence checks passed.'
