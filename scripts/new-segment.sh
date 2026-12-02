#!/usr/bin/env bash
# Create a new PvP Brackets level-segment repo (bracket-<MAX>) from bracket-core/templates.
#
# Usage:
#   ./scripts/new-segment.sh MIN MAX [--out DIR] [--no-git] [--no-commit]
#
# Example:
#   ./scripts/new-segment.sh 20 24      # creates ../bracket-24 (levels 20-24)
#
# --out DIR     parent directory for the new repo (default: the addons/ folder above bracket-core)
# --no-git      do not run git init
# --no-commit   git init + stage, but leave the initial commit to you
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib-scaffold.sh
source "$SCRIPT_DIR/lib-scaffold.sh"

OUT_DIR="$DEFAULT_ADDONS_DIR"
DO_GIT=1
DO_COMMIT=1
POSITIONAL=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --out) OUT_DIR="${2:?--out needs a directory}"; shift 2 ;;
    --no-git) DO_GIT=0; shift ;;
    --no-commit) DO_COMMIT=0; shift ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) POSITIONAL+=("$1"); shift ;;
  esac
done

if [[ ${#POSITIONAL[@]} -ne 2 ]]; then
  sed -n '2,13p' "$0" >&2
  exit 1
fi

MIN_ARG="${POSITIONAL[0]}"
MAX_ARG="${POSITIONAL[1]}"
if ! [[ "$MIN_ARG" =~ ^[0-9]+$ && "$MAX_ARG" =~ ^[0-9]+$ ]] || (( MIN_ARG < 1 || MIN_ARG > MAX_ARG )); then
  echo "MIN and MAX must be integers with 1 <= MIN <= MAX." >&2
  exit 1
fi

set_segment_vars "$MIN_ARG" "$MAX_ARG"
DEST="$OUT_DIR/$SLUG"
if [[ -e "$DEST" ]]; then
  echo "$DEST already exists; refusing to overwrite." >&2
  exit 1
fi

echo "==> Creating $SLUG (levels $MIN-$MAX) in $DEST"
mkdir -p "$DEST"
render_tree "$TEMPLATES_DIR/common" "$DEST"
render_tree "$TEMPLATES_DIR/segment" "$DEST"
fix_exec_bits "$DEST"

if [[ $DO_GIT -eq 1 ]]; then
  git -C "$DEST" init -q -b main
  git -C "$DEST" add -A
  git -C "$DEST" update-index --chmod=+x scripts/publish-local.sh scripts/release.sh .release/release.sh
  if [[ $DO_COMMIT -eq 1 ]]; then
    git -C "$DEST" commit -q -m "chore: scaffold $SLUG (levels $MIN-$MAX)"
    echo "==> Committed initial scaffold"
  fi
fi

echo "==> Done. Next: create the GitHub repo and CurseForge project (see $SLUG/docs/RELEASE.md)."
