# Segments and module layout

PvP Brackets is **one addon** for users, delivered as several addon folders. Each folder is its own git repo and its own CurseForge project, because a CurseForge GitHub webhook is configured per repository/project and that is simpler than packaging many addons from one repo.

## Modules

| Folder / repo | Levels | Global | Depends on |
| --- | --- | --- | --- |
| `bracket-core` | 10-59 (supported range) | `BracketCore` | none |
| `bracket-14` | 10-14 | `Bracket14` | `bracket-core` |
| `bracket-19` | 15-19 | `Bracket19` | `bracket-core` |
| `bracket-24` | 20-24 | `Bracket24` | `bracket-core` |
| `bracket-29` | 25-29 | `Bracket29` | `bracket-core` |
| `bracket-34` | 30-34 | `Bracket34` | `bracket-core` |
| `bracket-39` | 35-39 | `Bracket39` | `bracket-core` |
| `bracket-44` | 40-44 | `Bracket44` | `bracket-core` |
| `bracket-49` | 45-49 | `Bracket49` | `bracket-core` |
| `bracket-54` | 50-54 | `Bracket54` | `bracket-core` |
| `bracket-59` | 55-59 | `Bracket59` | `bracket-core` |

Naming: the slug is `bracket-<MAX level>`; the segment id is the same number as a string (`"14"`). Display titles read `PvP Brackets 10-14`. The core's title is `PvP Brackets Core`.

## How inheritance works

- A module's TOC has `## Dependencies: bracket-core`, so the client loads the core first and refuses to load a module without it.
- A module's `Data/Segment.lua` defines `<Global>.Segment = { id, addon, title, minLevel, maxLevel, gear, todo, shopping }`.
- A module's `Core.lua` calls `BracketCore:RegisterModule(<Global>)`. The core skips a module whose `Config.ENABLED` is false and prints registration errors.
- The registry (`bracket-core/Segment.lua`) rejects invalid levels, levels outside `Config.MIN_LEVEL`..`MAX_LEVEL`, duplicate ids, overlapping ranges and invalid content lists (`Model.lua`).
- The core owns the slash command `/bracket`. Modules add none.

All logic and shared data (registry, planner, game-state adapter, events) live in the core; see [API.md](API.md). Modules carry segment content and act as front-ends: their own UI and Options call the core API. Core offers no UI widgets and persists nothing; progress is derived from game state.

A module built against `RegisterModule` needs a core that has it. Release the core first.

## Adding a segment

```bash
cd addons/bracket-core
./scripts/new-segment.sh 60 64      # creates ../bracket-64 with git history started
```

Raise `MAX_LEVEL` in the core's `Config.lua` first if the new range is outside it. The script renders `templates/common` (scripts, tests, packaging, license) and `templates/segment` (addon files, docs) into the new repo.

## Changing shared files

`scripts/`, `.release/`, `.pkgmeta`, `.luarc.json`, `.gitignore`, `.gitattributes`, `LICENSE`, `docs/RELEASE.md` and the two release-helper tests come from `templates/common`. Edit the template, then run `scripts/sync-common.sh` and review `git diff` in each repo.
