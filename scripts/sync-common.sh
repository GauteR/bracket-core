#!/usr/bin/env bash
# Re-render the shared files from bracket-core/templates/common into module repos.
# Overwrites scripts/, tests/test_release_meta.lua, tests/test_changelog_meta.lua, .release/release.sh,
# .pkgmeta, .luarc.json, .gitignore, .gitattributes, LICENSE and docs/RELEASE.md. Leaves addon code,
# README, CHANGELOG and docs/CURSEFORGE.md alone. Review with `git diff` in each repo afterwards.
#
# Usage:
#   ./scripts/sync-common.sh                 # every bracket-* repo next to bracket-core
#   ./scripts/sync-common.sh DIR [DIR...]    # specific module repo directories
#   ./scripts/sync-common.sh --addons-dir D  # a different parent directory
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib-scaffold.sh
source "$SCRIPT_DIR/lib-scaffold.sh"

ADDONS_DIR="$DEFAULT_ADDONS_DIR"
TARGETS=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --addons-dir) ADDONS_DIR="${2:?--addons-dir needs a directory}"; shift 2 ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) TARGETS+=("$1"); shift ;;
  esac
done

if [[ ${#TARGETS[@]} -eq 0 ]]; then
  for d in "$ADDONS_DIR"/bracket-*/; do
    [[ -d "$d" ]] && TARGETS+=("${d%/}")
  done
fi

if [[ ${#TARGETS[@]} -eq 0 ]]; then
  echo "No bracket-* repos found under $ADDONS_DIR" >&2
  exit 1
fi

for dir in "${TARGETS[@]}"; do
  if [[ ! -d "$dir" ]]; then
    echo "Not a directory: $dir" >&2
    exit 1
  fi
  dir="$(cd "$dir" && pwd)"
  name="$(basename "$dir")"
  if [[ "$name" == "bracket-core" ]]; then
    set_core_vars
  else
    config="$dir/$name/Config.lua"
    if ! levels="$(read_segment_levels "$config")"; then
      echo "Skipping $dir (no segment Config.lua)" >&2
      continue
    fi
    read -r min max <<<"$levels"
    set_segment_vars "$min" "$max"
    if [[ "$SLUG" != "$name" ]]; then
      echo "Skipping $dir: folder name does not match levels ($SLUG expected)" >&2
      continue
    fi
  fi
  echo "==> Syncing $SLUG"
  render_tree "$TEMPLATES_DIR/common" "$dir"
  fix_exec_bits "$dir"
done
