# PvP Brackets Core

Core of **PvP Brackets** for **World of Warcraft: Forever**.

PvP Brackets is one addon for planning your PvP career one level segment (bracket) at a time: pick gear, then get a to-do and shopping list based on your character, racials and talents. One addon, `bracket-core`, covers every bracket from level 10 to 59.

| | |
| --- | --- |
| Interface | `16001` (Forever / build line 1.60.x) |
| Slash command | `/bracket` |
| Language | English |
| Version | From git tag via `@project-version@` in TOC (see [`docs/RELEASE.md`](docs/RELEASE.md)) |

## Brackets

Ten brackets of five levels each are built in: 10-14, 15-19, 20-24, 25-29, 30-34, 35-39, 40-44, 45-49, 50-54 and 55-59. The segment id is the max level as a string (`"14"` ... `"59"`). Data lives in [`bracket-core/Data/Segments.lua`](bracket-core/Data/Segments.lua). Details: [`docs/SEGMENTS.md`](docs/SEGMENTS.md).

## Status

Scaffold only. The core provides:

- a segment registry (`BracketCore:RegisterSegment`, `GetSegments`, `GetSegmentForLevel`) filled with the built-in brackets from `Data/Segments.lua`
- `/bracket window` (or the minimap button): opens the character-screen planner view (equipment slots, planned stats, planner tab) where any character can choose a bracket, class and race; the Options page is the fallback.
- `/bracket`: prints the core version, the registered brackets and which one covers your level
- a placeholder `BracketCore.Talents` module for the legacy talent point system (flag `TALENTS_ENABLED`, off), see [`docs/TALENTS.md`](docs/TALENTS.md)

The gear, to-do and shopping content of every bracket is still empty.

## Install

1. Copy `bracket-core` into your Forever AddOns directory:

   `World of Warcraft\_forever_\Interface\AddOns\bracket-core`

2. Restart the client or `/reload`.
3. Type `/bracket`.

## Development

- Feature flags: `ENABLED`, `CHARACTER_VIEW_ENABLED`, `TALENTS_ENABLED` in [`bracket-core/Config.lua`](bracket-core/Config.lua)
- Tests: `lua tests/test_*.lua` (the release and changelog meta tests run in the release script)
- Local install: `scripts/publish-local.sh` / `scripts/publish-local.ps1`
- Release: [`docs/RELEASE.md`](docs/RELEASE.md)
- Handoff (layout, release model, open steps): [`docs/HANDOFF.md`](docs/HANDOFF.md)

## License

All rights reserved, see [`LICENSE`](LICENSE).
