# HANDOFF — PvP Brackets

Decisions and per-feature "unverified in game" lists live in the workspace `MEMORIES.md` (in the parent `wow-addons` repo, outside this repo), section "PvP Brackets". This file holds the how-to: layout, release model, open steps, pitfalls.

Current status (2026-12-23): all ten brackets and the character view are built into `bracket-core`. `Segment.gear` is still empty in every bracket. Nothing has been tested in-game.

## What this is

**PvP Brackets** plans a PvP career per level segment (10-14, 15-19 … 55-59) on World of Warcraft: Forever (`Interface: 16001`): choose gear and get a todo/shopping list based on choices, character, racials and talents. Talents from the legacy point system should be **readable** and/or **addable** in the UI.

For users PvP Brackets is **one addon**; docs in every repo say so. Technically it is the single addon `bracket-core` (one git repo, one CurseForge project).

## Repo

`addons/bracket-core` mirrors `addons/snippets/`: nested addon folder (`bracket-core/bracket-core/`), `README.md`, `docs/CURSEFORGE.md`, `docs/RELEASE.md`, `CHANGELOG.md`, `LICENSE`, `.pkgmeta`, `.luarc.json`, `scripts/`, `tests/`, `.release/release.sh` (packager v2.7.0). Licence is All rights reserved (GauteR), a deliberate deviation from the workspace MIT default.

Brackets: ids `14`, `19`, ... `59` (the max level as a string), defined in `bracket-core/Data/Segments.lua`.

## Architecture

- Architecture, registry rules and API: `docs/API.md`, `docs/SEGMENTS.md`, `docs/TALENTS.md`. Decisions: MEMORIES.
- Brackets: `Data/Segments.lua` registers every bracket with `BracketCore:RegisterSegment`. `RegisterModule` stays for third-party addons;
- UI: `UI/CharacterView.lua` is the planner host (priority 10); the Options page is the fallback.
- Slash commands: core owns the only one, `/bracket` (status, `window`, `summary <level>`).
- Talents: `BracketCore.Talents` is a stub (`TALENTS_ENABLED=false`; `Read` returns `nil, "not implemented"`, `Add` returns `false, "not implemented"`).
- Persistence: SavedVariables are allowed (`BracketCoreDB` holds settings and context). Whether they survive a cold start in Forever is unverified.

## Changing the level range

Change `MIN_LEVEL` / `MAX_LEVEL` in core `Config.lua`; `RegisterBuiltInSegments` steps in blocks of five from `MIN_LEVEL`.

## Release model

Version (`VERSION` on its own line in `Config.lua`) and tag `v<VERSION>`. `scripts/release.sh [--dry-run] [--skip-tests]`: tests, update `CHANGELOG.md` from conventional commits, commit, annotated tag + push, packager zip, `gh release create`. The scripts load no `.env`/tokens and do not upload to CurseForge; CurseForge packages and uploads from the pushed tag via a GitHub webhook (set up by the owner). Details: `docs/RELEASE.md`. Run releases from the primary checkout (not a worktree).

## Verified

- `lua tests/test_*.lua` green in core without any sibling repo (2026-12-23).

## Not verified / not done (status as of 2026-12-02 unless noted)

- No in-game test (no Forever client): `/reload`, `/bracket`, dependency loading, `publish-local.*` (only `bash -n`), the PowerShell scripts (`release.ps1`, `publish-local.ps1`, `*.ps1` wrappers). API-level unverified items per feature: MEMORIES.
- No real release run (tag/push/`gh release`).
- The `bracket-core` project has no `## X-Curse-Project-ID` in the TOC yet.
- Parent `README.md` has no GitHub links for Bracket (as of 2026-12-02).
- Feature work follows the worktree rule: `<repo>/.worktree/<name>`.

## Open points / next steps

- [ ] Make the repo public when ready (the CurseForge webhook needs access), set up the CurseForge project and webhook, add `## X-Curse-Project-ID` to the TOC. Done when a pushed tag produces a CurseForge file.
- [ ] Run `scripts/release.sh --dry-run`, then the real release. Done when tag `v<VERSION>` and a GitHub Release exist.
- [ ] Research the legacy point system (`research` skill): which Forever API gives talent points, data format (pure Lua), read vs. add flow, persistence. Done when the findings are in `docs/TALENTS.md` and the "not investigated" note in MEMORIES is updated.
- [ ] Fill the gear, todo and shopping lists of every bracket (see `docs/SEGMENTS.md`). Done when `Segment.gear` is non-empty in all ten brackets and `tests/test_integration.lua` passes.
- [ ] Decide whether `/bracket` gets subcommands beyond `window` and `summary`, and whether segments should be shown or hidden for players outside the level range. Done when the decision is recorded in MEMORIES.
- [ ] Test in-game on a Forever client. Done when each item in the "Not verified" list above has been run and its result recorded in MEMORIES.

Planner data model, planner logic and the core UI (formerly open steps 6 and 7) are implemented in core; the remaining gaps (wishlist/"run", spec) are listed in MEMORIES.

## Pitfalls

- `release.ps1` loops over `Get-ChildItem tests -Filter test_*.lua` (no hardcoded test list); `sed` on such files can delete whole lines (see MEMORIES).
- Global `core.autocrlf=true` on this machine gives LF-to-CRLF warnings on `git add`; the index stores LF. Files are LF.
- `tests/_load.lua` loads core without `Data/Segments.lua` and without the character view, so unit tests start with an empty registry; use `t.load_segments()` for the built-in brackets.
