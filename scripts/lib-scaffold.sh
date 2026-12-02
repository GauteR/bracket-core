#!/usr/bin/env bash
# Shared helpers for new-segment.sh and sync-common.sh (sourced, not run).
#
# Templates live in bracket-core/templates:
#   common/   rendered into every module repo (scripts, tests, packaging, license). Synced by sync-common.sh.
#   segment/  seeded once when a level segment repo is created (addon files, README, docs, tests, CHANGELOG).
#
# Tokens: {{SLUG}} {{TITLE}} {{ENVVAR}} {{GLOBAL}} {{GLOBALS}} {{MIN}} {{MAX}} {{SEGID}}

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CORE_REPO_ROOT="$(cd "$LIB_DIR/.." && pwd)"
TEMPLATES_DIR="$CORE_REPO_ROOT/templates"
DEFAULT_ADDONS_DIR="$(cd "$CORE_REPO_ROOT/.." && pwd)"

# Set the token values for one module.
#   set_core_vars
#   set_segment_vars MIN MAX
set_core_vars() {
  SLUG="bracket-core"
  TITLE="PvP Brackets Core"
  ENVVAR="BRACKET_CORE"
  GLOBAL="BracketCore"
  GLOBALS='"BracketCore",'
  MIN=""
  MAX=""
  SEGID=""
}

set_segment_vars() {
  MIN="$1"
  MAX="$2"
  SLUG="bracket-${MAX}"
  TITLE="PvP Brackets ${MIN}-${MAX}"
  ENVVAR="BRACKET_${MAX}"
  GLOBAL="Bracket${MAX}"
  # \n is expanded by GNU sed in the replacement text.
  GLOBALS='"BracketCore",\n      "'"${GLOBAL}"'",'
  SEGID="$MAX"
}

# Render one template file to a destination file (LF line endings, tokens replaced).
render_file() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  sed \
    -e "s|{{GLOBALS}}|${GLOBALS}|g" \
    -e "s|{{SLUG}}|${SLUG}|g" \
    -e "s|{{TITLE}}|${TITLE}|g" \
    -e "s|{{ENVVAR}}|${ENVVAR}|g" \
    -e "s|{{GLOBAL}}|${GLOBAL}|g" \
    -e "s|{{MIN}}|${MIN}|g" \
    -e "s|{{MAX}}|${MAX}|g" \
    -e "s|{{SEGID}}|${SEGID}|g" \
    "$src" >"$dest"
}

# Render a whole template tree into DEST (paths may contain {{SLUG}}).
render_tree() {
  local src_root="$1" dest_root="$2"
  local file rel
  while IFS= read -r file; do
    rel="${file#"$src_root"/}"
    rel="${rel//\{\{SLUG\}\}/$SLUG}"
    render_file "$file" "$dest_root/$rel"
  done < <(find "$src_root" -type f | sort)
}

# Restore execute bits on shell entry points.
fix_exec_bits() {
  local dest="$1" f
  for f in "$dest"/scripts/*.sh "$dest"/.release/release.sh; do
    [[ -f "$f" ]] && chmod +x "$f"
  done
  return 0
}

# Read MIN_LEVEL / MAX_LEVEL from an existing segment Config.lua.
read_segment_levels() {
  local config="$1" min max
  min="$(sed -nE 's/^[[:space:]]*MIN_LEVEL[[:space:]]*=[[:space:]]*([0-9]+).*/\1/p' "$config" | head -n 1)"
  max="$(sed -nE 's/^[[:space:]]*MAX_LEVEL[[:space:]]*=[[:space:]]*([0-9]+).*/\1/p' "$config" | head -n 1)"
  if [[ -z "$min" || -z "$max" ]]; then
    echo "Could not read MIN_LEVEL/MAX_LEVEL from $config" >&2
    return 1
  fi
  printf '%s %s\n' "$min" "$max"
}
