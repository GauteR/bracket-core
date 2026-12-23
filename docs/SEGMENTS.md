# Segments

PvP Brackets is **one addon**: `bracket-core`. It contains the planner back-end, the shared UI and the data of every bracket.

## Brackets

| Id | Levels | Title |
| --- | --- | --- |
| `14` | 10-14 | PvP Brackets 10-14 |
| `19` | 15-19 | PvP Brackets 15-19 |
| `24` | 20-24 | PvP Brackets 20-24 |
| `29` | 25-29 | PvP Brackets 25-29 |
| `34` | 30-34 | PvP Brackets 30-34 |
| `39` | 35-39 | PvP Brackets 35-39 |
| `44` | 40-44 | PvP Brackets 40-44 |
| `49` | 45-49 | PvP Brackets 45-49 |
| `54` | 50-54 | PvP Brackets 50-54 |
| `59` | 55-59 | PvP Brackets 55-59 |

The id is the max level as a string. Titles come from the locale key `SEGMENT_TITLE` (`PvP Brackets %d-%d`).

## How brackets are registered

- `Data/Segments.lua` builds one definition per five levels (`BracketCore.BuildSegment`) and registers it with `BracketCore:RegisterSegment` (`RegisterBuiltInSegments`, skipped when `Config.ENABLED` is false). Definition: `{ id, addon = "bracket-core", title, minLevel, maxLevel, gear, todo, shopping }`.
- The registry (`Segment.lua`) rejects invalid levels, levels outside `Config.MIN_LEVEL`..`MAX_LEVEL`, duplicate ids, overlapping ranges and invalid content lists (`Model.lua`).
- Core owns the slash command `/bracket` and the only UI (character view, Options page, minimap button).
- `RegisterModule` and `RegisterSegment` stay public for third-party addons.

All logic and shared data (registry, planner, game-state adapter, events) live in core; see [API.md](API.md).

## Filling a bracket with content

Edit the `gear`, `todo` and `shopping` lists of the bracket. Today `BuildSegment` returns empty lists; add per-bracket content tables (for example `Data/Content/<id>.lua`) that `BuildSegment` merges in. The list schema is validated by `Model.lua`.

## Changing the level range

Change `MIN_LEVEL` / `MAX_LEVEL` in `Config.lua`; `RegisterBuiltInSegments` steps in blocks of five from `MIN_LEVEL`.
