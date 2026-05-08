#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

XSLT_FILE="$SCRIPT_DIR/nlk-convert-fat-download.xsl"
DEFAULT_OUTPUT="$REPO_ROOT/input/vocabulary/codesystem-nlk.xml"
FAT_DOWNLOAD_URL="https://fat.kote.helsedirektoratet.no/api/code-systems/NLK/download/XML"

usage() {
  cat <<'EOF'
Usage:
  scripts/nlk-convert-fat-download.sh [--download] [--include-all] [INPUT_XML] [OUTPUT_XML]

Options:
  --download    Fetch the latest NLK XML from FAT before converting.
                The file is saved in scripts/ using the server-supplied filename
                (e.g. scripts/NLK-2026-05-08-1100.xml) and then used as input.
  --include-all Include all codes regardless of prefix (default: only NOR codes).

Defaults:
  INPUT_XML   Latest scripts/NLK-*.xml file (or newly downloaded file)
  OUTPUT_XML  input/vocabulary/codesystem-nlk.xml

Examples:
  scripts/nlk-convert-fat-download.sh --download
  scripts/nlk-convert-fat-download.sh
  scripts/nlk-convert-fat-download.sh scripts/NLK-2026-05-08-0805.xml
  scripts/nlk-convert-fat-download.sh scripts/NLK-2026-05-08-0805.xml input/vocabulary/codesystem-nlk.xml
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

if ! command -v xsltproc >/dev/null 2>&1; then
  echo "Error: xsltproc is required but not installed." >&2
  exit 1
fi

# Optional --include-all flag
INCLUDE_ALL="false"
if [[ "${1:-}" == "--include-all" ]]; then
  INCLUDE_ALL="true"
  shift
fi

# Optional download step: --download as first argument
if [[ "${1:-}" == "--download" ]]; then
  shift
  if ! command -v curl >/dev/null 2>&1; then
    echo "Error: curl is required for --download but not installed." >&2
    exit 1
  fi
  echo "Downloading NLK XML from FAT..."
  # -O uses the server-supplied filename; -J honours Content-Disposition
  (cd "$SCRIPT_DIR" && curl -fsSL -O -J \
    -H 'accept: application/octet-stream' \
    "$FAT_DOWNLOAD_URL")
  DOWNLOADED="$(ls -1t "$SCRIPT_DIR"/NLK-*.xml 2>/dev/null | head -n 1 || true)"
  echo "Downloaded: $DOWNLOADED"
fi

DEFAULT_INPUT="$(ls -1t "$SCRIPT_DIR"/NLK-*.xml 2>/dev/null | head -n 1 || true)"

INPUT_XML="${1:-$DEFAULT_INPUT}"
OUTPUT_XML="${2:-$DEFAULT_OUTPUT}"

if [[ -z "$INPUT_XML" ]]; then
  echo "Error: no input XML found. Use --download or place a file matching scripts/NLK-*.xml." >&2
  exit 2
fi

if [[ ! -f "$INPUT_XML" ]]; then
  echo "Error: input XML not found: $INPUT_XML" >&2
  exit 2
fi

if [[ ! -f "$XSLT_FILE" ]]; then
  echo "Error: XSLT not found: $XSLT_FILE" >&2
  exit 2
fi

mkdir -p "$(dirname "$OUTPUT_XML")"

# Keep conversion timestamp stable and explicit in generated CodeSystem metadata.
CS_DATE="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

xsltproc \
  --stringparam cs-date "$CS_DATE" \
  --stringparam includeAll "$INCLUDE_ALL" \
  "$XSLT_FILE" \
  "$INPUT_XML" \
  > "$OUTPUT_XML"

echo "Converted $INPUT_XML -> $OUTPUT_XML"
echo "CodeSystem date set to $CS_DATE"
