#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

ts_out=""
c_out=""
flatc_bin="${FLATC_BIN:-flatc}"
flatcc_bin="${FLATCC_BIN:-$ROOT/vendor/flatcc/bin/flatcc}"

usage() {
  cat <<'EOF'
Usage: v2_flatcc_schema/tools/generate.sh [options]

Options:
  --ts-out <path>
  --c-out <path>
  --flatc-bin <path>
  --flatcc-bin <path>
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --ts-out)
      ts_out="$2"
      shift 2
      ;;
    --c-out)
      c_out="$2"
      shift 2
      ;;
    --flatc-bin)
      flatc_bin="$2"
      shift 2
      ;;
    --flatcc-bin)
      flatcc_bin="$2"
      shift 2
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      echo "unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

[ -n "$ts_out$c_out" ] || {
  echo "at least one of --ts-out or --c-out is required" >&2
  exit 1
}

tmp_root="$(mktemp -d "${TMPDIR:-/tmp}/cue2keys-schema.XXXXXX")"
trap 'rm -rf "$tmp_root"' EXIT

if [ -n "$ts_out" ]; then
  command -v "$flatc_bin" >/dev/null 2>&1 || {
    echo "flatc not found: $flatc_bin" >&2
    exit 1
  }
  mkdir -p "$tmp_root/ts"
  "$flatc_bin" --ts --gen-all --gen-object-api --filename-suffix '' -o "$tmp_root/ts" \
    "$ROOT/schema/pendant.fbs" "$ROOT/schema/module.fbs"
  rm -rf "$ts_out"
  mkdir -p "$ts_out"
  rsync -a --delete "$tmp_root/ts"/ "$ts_out"/
fi

if [ -n "$c_out" ]; then
  [ -x "$flatcc_bin" ] || {
    echo "flatcc not found or not executable: $flatcc_bin" >&2
    exit 1
  }

  mkdir -p "$tmp_root/c/pendant" "$tmp_root/c/module"
  "$flatcc_bin" -a -o "$tmp_root/c/pendant" "$ROOT/schema/pendant.fbs"
  "$flatcc_bin" -a -o "$tmp_root/c/module" "$ROOT/schema/module.fbs"
  rm -rf "$c_out"
  mkdir -p "$c_out"
  rsync -a --delete "$tmp_root/c"/ "$c_out"/
fi
