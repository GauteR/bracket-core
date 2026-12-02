# {{TITLE}}

Level **{{MIN}}-{{MAX}}** module of **PvP Brackets** for **World of Warcraft: Forever**.

PvP Brackets is one addon for planning your PvP career one level segment at a time: pick gear, then get a to-do and shopping list based on your character, racials and talents. It is distributed as a core addon plus one module per segment so you only install the brackets you play. This module holds the content for levels {{MIN}}-{{MAX}}.

| | |
| --- | --- |
| Interface | `16001` (Forever / build line 1.60.x) |
| Requires | `bracket-core` (the PvP Brackets core addon) |
| Slash command | `/bracket` (provided by the core) |
| Language | English |
| Version | From git tag via `@project-version@` in TOC (see [`docs/RELEASE.md`](docs/RELEASE.md)) |

## Status

Scaffold only: the module registers its level range with the core. Gear, to-do and shopping content is not implemented yet.

## Install

1. Install `bracket-core` and this module (CurseForge / your client), **or** copy both folders into:

   `World of Warcraft\_forever_\Interface\AddOns\`

2. Restart the client or `/reload`.
3. Type `/bracket` to see the registered segments.

## Development

- Feature flag: `ENABLED` in [`{{SLUG}}/Config.lua`]({{SLUG}}/Config.lua)
- Static data: [`{{SLUG}}/Data/Segment.lua`]({{SLUG}}/Data/Segment.lua)
- Tests: `lua tests/test_segment.lua`
- Local install: `scripts/publish-local.sh` / `scripts/publish-local.ps1`
- Release: see [`docs/RELEASE.md`](docs/RELEASE.md)
- Shared scripts are rendered from the `bracket-core` repo (`templates/`, `scripts/new-segment.sh`, `scripts/sync-common.sh`).

## License

All rights reserved, see [`LICENSE`](LICENSE).
