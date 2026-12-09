# HANDOFF — PvP Brackets

Decisions and per-feature "unverified in game" lists live in the workspace `MEMORIES.md` (in the parent `wow-addons` repo, outside this repo), section "PvP Brackets". This file holds the how-to: layout, generate/sync commands, release model, open steps, pitfalls.

Current status (from MEMORIES, 2026-12-05): `planner-backend` is merged to `main` in `bracket-core` and `bracket-14`; core owns the planner back-end, shared UI and the only Options page. Later branches (`planner-context`, `ui-lib`, `character-view`, `icon-logo`, `options-no-summary`, `options-ui`) are not committed. `Segment.gear` is still empty in all modules. Nothing has been tested in-game.

## What this is

**PvP Brackets** plans a PvP career per level segment (10-14, 15-19 … 55-59) on World of Warcraft: Forever (`Interface: 16001`): choose gear and get a todo/shopping list based on choices, character, racials and talents. Talents from the legacy point system should be **readable** and/or **addable** in the UI.

For users PvP Brackets is **one addon**; docs in every repo say so. Technically it is a core plus ten segment modules, each in its own git repo and its own CurseForge project (owner decision: a CurseForge webhook is easier to set up per project than in a monorepo).

## Repos (all under `addons/`, branch `main`)

| Folder / repo | Levels | TOC title | Global | Dependency |
| --- | --- | --- | --- | --- |
| `addons/bracket-core` | 10-59 (supported range) | PvP Brackets Core | `BracketCore` | — |
| `addons/bracket-14` | 10-14 | PvP Brackets 10-14 | `Bracket14` | bracket-core |
| `addons/bracket-19` | 15-19 | PvP Brackets 15-19 | `Bracket19` | bracket-core |
| `addons/bracket-24` | 20-24 | PvP Brackets 20-24 | `Bracket24` | bracket-core |
| `addons/bracket-29` | 25-29 | PvP Brackets 25-29 | `Bracket29` | bracket-core |
| `addons/bracket-34` | 30-34 | PvP Brackets 30-34 | `Bracket34` | bracket-core |
| `addons/bracket-39` | 35-39 | PvP Brackets 35-39 | `Bracket39` | bracket-core |
| `addons/bracket-44` | 40-44 | PvP Brackets 40-44 | `Bracket44` | bracket-core |
| `addons/bracket-49` | 45-49 | PvP Brackets 45-49 | `Bracket49` | bracket-core |
| `addons/bracket-54` | 50-54 | PvP Brackets 50-54 | `Bracket54` | bracket-core |
| `addons/bracket-59` | 55-59 | PvP Brackets 55-59 | `Bracket59` | bracket-core |

Slug = `bracket-<MAX level>`, segment id = the same number as a string (`"14"`). Each repo mirrors `addons/snippets/`: nested addon folder (`<slug>/<slug>/`), `README.md`, `docs/CURSEFORGE.md`, `docs/RELEASE.md`, `CHANGELOG.md`, `LICENSE`, `.pkgmeta`, `.luarc.json`, `scripts/`, `tests/`, `.release/release.sh` (packager v2.7.0). Licence is All rights reserved (GauteR), a deliberate deviation from the workspace MIT default (`AGENTS.md` in the parent `wow-addons` repo).

## Architecture

- Architecture, registry rules and API: `docs/API.md`, `docs/SEGMENTS.md`, `docs/TALENTS.md`. Decisions: MEMORIES.
- Segment module (`bracket-NN/bracket-NN/`): `## Dependencies: bracket-core`; `Config.lua`, `Locale`, `Data/Segment.lua` (`<Global>.Segment = {id, addon, title, minLevel, maxLevel, gear, todo, shopping}`), `Core.lua` (calls `BracketCore:RegisterSegment` and `BracketCore:RegisterModule`). Release core before modules: a new module against an old core silently fails to register.
- Slash commands: core owns `/bracket` (status, `window`, `summary <level>`). `bracket-14` adds `/bracket14` on the uncommitted `character-view` branch (status as of 2026-12-05).
- Talents: `BracketCore.Talents` is a stub (`TALENTS_ENABLED=false`; `Read` returns `nil, "not implemented"`, `Add` returns `false, "not implemented"`).
- Persistence: SavedVariables are allowed (`BracketCoreDB` holds settings and context). Whether they survive a cold start in Forever is unverified.

## Generating and sharing files

`bracket-14` is the manual reference module: other segments copy from it by hand, and nothing is synced from it into `templates/` (owner decision 2026-12-05). Shared infrastructure still comes from `addons/bracket-core/templates/`:

- `templates/common/` is shared across repos: `scripts/` (publish-local + release `.sh`/`.ps1`, `release_meta.lua`, `changelog_meta.lua`, `update_changelog.lua`, `forever-addons.path.example`), `tests/test_release_meta.lua`, `tests/test_changelog_meta.lua`, `.release/release.sh`, `.pkgmeta`, `.luarc.json`, `.gitignore`, `.gitattributes`, `LICENSE`, `docs/RELEASE.md`.
- `templates/segment/` seeds a new repo at creation: addon files, `README.md`, `docs/CURSEFORGE.md`, `CHANGELOG.md`, `tests/test_segment.lua`. Existing segment code is no longer regenerated from it (status as of 2026-12-02 for how far the templates match `bracket-14`; compare before seeding a new segment).
- Tokens: `{{SLUG}} {{TITLE}} {{ENVVAR}} {{GLOBAL}} {{GLOBALS}} {{MIN}} {{MAX}} {{SEGID}}` (see `scripts/lib-scaffold.sh`).

Commands (from the `bracket-core` repo root, Git Bash; `.ps1` wrappers exist):

```bash
./scripts/new-segment.sh 60 64            # new repo ../bracket-64 (git init + commit). Flags: --out DIR, --no-git, --no-commit
./scripts/sync-common.sh                  # re-render common files into all bracket-* repos (review git diff in each)
./scripts/sync-common.sh .                # core only
```

Change shared scripts **in `templates/common`**, then run `sync-common.sh`. To support levels outside 10-59, raise `MAX_LEVEL` in core `Config.lua` first.

## Release model

Per repo, independent version (`VERSION` on its own line in each repo's `Config.lua`) and tag `v<VERSION>`. `scripts/release.sh [--dry-run] [--skip-tests]`: tests, update `CHANGELOG.md` from conventional commits, commit, annotated tag + push, packager zip, `gh release create`. The scripts load no `.env`/tokens and do not upload to CurseForge; CurseForge packages and uploads from the pushed tag via a GitHub webhook (set up by the owner). Details: `docs/RELEASE.md` in each repo. Run releases from the primary checkout (not a worktree). Release order: core first, then modules.

Segment `README.md` and `docs/CURSEFORGE.md` say the module requires `bracket-core`; swap in a CurseForge link once the projects exist.

## Verified (status as of 2026-12-02)

- `lua tests/test_*.lua` green in all 11 repos; `scripts/release.sh --dry-run` in `bracket-core` and `bracket-14` produced a zip with only `<slug>/` (no docs/tests/scripts), packaged TOC with `Interface: 16001` and the `bracket-core` dependency.

## Not verified / not done (status as of 2026-12-02 unless noted)

- No in-game test (no Forever client): `/reload`, `/bracket`, dependency loading, `publish-local.*` (only `bash -n`), the PowerShell scripts (`release.ps1`, `publish-local.ps1`, `*.ps1` wrappers). API-level unverified items per feature: MEMORIES.
- No real release run (tag/push/`gh release`).
- GitHub: 11 **private** repos `GauteR/bracket-*` created 2026-12-02, `origin` set, `main` pushed. No CurseForge projects or webhooks and no `## X-Curse-Project-ID` in the TOCs (outward-facing, done by the owner).
- Parent `README.md` has no GitHub links for Bracket (as of 2026-12-02).
- Feature work follows the worktree rule: `<repo>/.worktree/<name>`.

## Open points / next steps

- [ ] Make the repos public when ready (the CurseForge webhook needs access). Done when `gh repo view GauteR/bracket-core --json visibility` reports `PUBLIC` for all 11 repos.
- [ ] Create 11 CurseForge projects, set up a webhook per repo, add `## X-Curse-Project-ID` to each TOC (edit in the repo, not in the template: the ID is per project). Done when each repo's TOC has the ID and a pushed tag produces a CurseForge file.
- [ ] Add GitHub links to parent `README.md` and to the segment/core docs. Done when every `bracket-*` repo is linked from the parent README.
- [ ] Run `scripts/release.sh --dry-run` in every repo, then the real release (core first). Done when each repo has tag `v<VERSION>` and a GitHub Release.
- [ ] Research the legacy point system (`research` skill): which Forever API gives talent points, data format (pure Lua), read vs. add flow, persistence. Done when the findings are in `docs/TALENTS.md` and the "not investigated" note in MEMORIES is updated.
- [ ] Fill `Data/Segment.lua` (gear, goals, shopping) per segment, using `bracket-14` as the reference. Done when `Segment.gear` is non-empty in all ten modules and `tests/test_integration.lua` passes in core.
- [ ] Decide whether `/bracket` gets subcommands beyond `window` and `summary`, and whether segments should be shown or hidden for players outside the level range. Done when the decision is recorded in MEMORIES.
- [ ] Test in-game on a Forever client. Done when each item in the "Not verified" list above has been run and its result recorded in MEMORIES.

Planner data model, planner logic and the core UI (formerly open steps 6 and 7) are implemented in core; the remaining gaps (wishlist/"run", spec) are listed in MEMORIES.

## Pitfalls

- `release.ps1` loops over `Get-ChildItem tests -Filter test_*.lua` (no hardcoded test list); `sed` on such files can delete whole lines (see MEMORIES).
- `sync-common.sh` overwrites `scripts/`, `.pkgmeta`, `LICENSE` and others in all repos; local edits there are lost.
- Global `core.autocrlf=true` on this machine gives LF-to-CRLF warnings on `git add`; the index stores LF. Templates and generated files are LF.
- `tests/test_integration.lua` in core fails on `main` unless all ten sibling repos exist locally (set `BRACKET_ADDONS_DIR` to override the location).
