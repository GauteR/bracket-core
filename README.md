# PvP Brackets Core

Core of **PvP Brackets** for **World of Warcraft: Forever**.

PvP Brackets is one addon for planning your PvP career one level segment (bracket) at a time: pick gear, then get a to-do and shopping list based on your character, racials and talents. It ships as this core plus one module per level segment, so you only install the brackets you play. Every module depends on `bracket-core`.

| | |
| --- | --- |
| Interface | `16001` (Forever / build line 1.60.x) |
| Slash command | `/bracket` |
| Language | English |
| Version | From git tag via `@project-version@` in TOC (see [`docs/RELEASE.md`](docs/RELEASE.md)) |

## Modules

| Module | Levels | Repo / addon folder |
| --- | --- | --- |
| Core | 10-59 | `bracket-core` |
| PvP Brackets 10-14 | 10-14 | `bracket-14` |
| PvP Brackets 15-19 | 15-19 | `bracket-19` |
| PvP Brackets 20-24 | 20-24 | `bracket-24` |
| PvP Brackets 25-29 | 25-29 | `bracket-29` |
| PvP Brackets 30-34 | 30-34 | `bracket-34` |
| PvP Brackets 35-39 | 35-39 | `bracket-39` |
| PvP Brackets 40-44 | 40-44 | `bracket-44` |
| PvP Brackets 45-49 | 45-49 | `bracket-49` |
| PvP Brackets 50-54 | 50-54 | `bracket-54` |
| PvP Brackets 55-59 | 55-59 | `bracket-59` |

Each module is its own repo and its own CurseForge project (one GitHub webhook per project), but is documented to users as part of one addon. Details: [`docs/SEGMENTS.md`](docs/SEGMENTS.md).

## Status

Scaffold only. The core provides:

- a segment registry (`BracketCore:RegisterSegment`, `GetSegments`, `GetSegmentForLevel`) that modules fill from their `Data/Segment.lua`
- `/bracket window` (or the minimap button): opens the planner page in Options → AddOns, where any character can choose a bracket, class, faction and race.
- `/bracket`: prints the core version, the loaded modules and which one covers your level
- a placeholder `BracketCore.Talents` module for the legacy talent point system (flag `TALENTS_ENABLED`, off), see [`docs/TALENTS.md`](docs/TALENTS.md)

Gear, to-do and shopping planning, and any UI, are not implemented yet.

## Install

1. Copy `bracket-core` and the bracket module(s) you want into your Forever AddOns directory, for example:

   `World of Warcraft\_forever_\Interface\AddOns\bracket-core`

2. Restart the client or `/reload`.
3. Type `/bracket`.

## Development

- Feature flags: `ENABLED`, `TALENTS_ENABLED` in [`bracket-core/Config.lua`](bracket-core/Config.lua)
- Tests: `lua tests/test_segment_registry.lua`, `lua tests/test_talents_stub.lua`
- Local install: `scripts/publish-local.sh` / `scripts/publish-local.ps1`
- Release: [`docs/RELEASE.md`](docs/RELEASE.md)
- Handoff (layout, generate/sync commands, release model, open steps): [`docs/HANDOFF.md`](docs/HANDOFF.md)
- New level segment: `scripts/new-segment.sh MIN MAX` (renders `templates/` into a new repo next to this one)
- Shared scripts: edit `templates/common`, then `scripts/sync-common.sh` to propagate to all module repos

## License

All rights reserved, see [`LICENSE`](LICENSE).
