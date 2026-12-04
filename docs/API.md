# bracket-core API

`bracket-core` is the back-end: it owns all logic and shared data. The `bracket-NN` modules and any UI addon are front-ends that call this API. Core has no UI and stores nothing (no SavedVariables); progress is derived from game state each time.

All functions are methods on the global `BracketCore` unless noted. Feature flags live in `BracketCore.Config`: `ENABLED` (master switch), `PLANNER_ENABLED`, `EVENTS_ENABLED`, `TALENTS_ENABLED`.

## Registration

| Call | Purpose |
| --- | --- |
| `RegisterModule(addon)` | Used by a module's `Core.lua`. Needs `addon.Segment`; skips when `addon.Config.ENABLED == false`; prints failures in chat. Returns `true` or `false, err`. |
| `RegisterSegment(def)` | Validates levels, overlap, duplicate id and content lists (see Model). Returns `true` or `false, err`. Fails when core `Config.ENABLED` is false. |
| `GetSegments()` | Copy of the list sorted by `minLevel`. |
| `GetSegmentForLevel(level)` | Segment covering the level, or `nil`. |

## Content model (`Segment.gear`, `.todo`, `.shopping`)

Each list holds items:

```lua
{ id = "helm", kind = "item", ref = 12345, slot = 1,       -- gear: done when this item is equipped in the slot
  qty = 5,                                                  -- shopping: need this many (default 1)
  classes = { "WARRIOR" }, factions = { "Alliance" }, races = { "Human" },  -- optional filters (client tokens)
  note = "text" }
```

- `kind`: `item` (itemID in `ref`), `quest` (questID in `ref`) or `custom` (no `ref`; progress cannot be derived).
- `id` must be a unique non-empty string within its list. Lists may be missing or empty.
- Filters use client tokens (`UnitClass` token, `UnitFactionGroup`, `UnitRace` token). Unknown player traits never exclude an item.

## Planner (`BracketCore.Planner`, plain functions)

Pass a segment id, or omit it for the player's current segment. Each returns `nil, err` when the planner is disabled or no segment applies.

| Call | Returns |
| --- | --- |
| `GetActiveSegment()` | segment for the player's level, or `nil` |
| `GetGear(id)`, `GetTodo(id)`, `GetShopping(id)` | items filtered for the player |
| `GetProgress(id)` | `{ gear = {...}, todo = {...}, shopping = {...} }` with entries `{ item, done, have, need, derivable }` |
| `GetSummary(id)` | `{ segmentId, done, total, percent, gear = {done,total}, todo = {...}, shopping = {...} }`; non-derivable entries are not counted |

## Events

`RegisterCallback(event, fn)` returns `fn`; `UnregisterCallback(event, fn)`. A failing subscriber never breaks the others.

| Event | Arguments | When |
| --- | --- | --- |
| `SEGMENT_REGISTERED` | `segment` | a segment was accepted |
| `SEGMENT_CHANGED` | `segment or nil, level` | `PLAYER_LEVEL_UP` moved the player into another segment |
| `STATE_CHANGED` | none | level up, equipment, bag or quest log change; re-read `GetProgress` |

## Shared helpers

- `Print(message)` writes to chat with the PvP Brackets prefix.
- `T(key, ...)` formats a core locale string.
- `GameAPI` is the only code that calls the WoW client. Tests call `BracketCore.GameAPI:SetProvider(fake)`.

## Slash command

`/bracket` or `/bracket status` lists modules and the segment for your level. `/bracket summary` prints planner progress for the current segment.
