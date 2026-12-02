#!/usr/bin/env bash
# Gera docs/GDD_v1.0.pdf a partir de docs/GDD_v1.0.md.
# Requisitos: pandoc e Node.js com o pacote playwright (Chromium instalado).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/docs/GDD_v1.0.md"
OUT="$ROOT/docs/GDD_v1.0.pdf"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK:?}"' EXIT

cp "$ROOT/tools/gdd/style.css" "$WORK/style.css"
# A primeira linha (título H1) é substituída pela capa do template.
tail -n +2 "$SRC" | pandoc \
  --from gfm --to html5 --standalone \
  --template "$ROOT/tools/gdd/template.html" \
  --toc --toc-depth 2 \
  --metadata title="CODE//BREAK — GDD v1.0" \
  --metadata date="02/12/2026" \
  --output "$WORK/gdd.html"
node "$ROOT/tools/gdd/print_pdf.js" "$WORK/gdd.html" "$OUT"
echo "PDF gerado em $OUT"
