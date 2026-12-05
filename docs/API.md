# bracket-core API

`bracket-core` is the back-end: it owns all logic and shared data. The `bracket-NN` modules and any UI addon are front-ends that call this API. Core hosts the shared planner UI. Progress is derived from game state each time; only user choices (planning context, minimap button position) are saved, in the SavedVariables table `BracketCoreDB` (`Config.PERSIST_ENABLED`).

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

Pass a segment id, or omit it for the bracket of the planning context (see below). Each returns `nil, err` when the planner is disabled or no segment applies.

| Call | Returns |
| --- | --- |
| `GetActiveSegment()` | segment for the player's level, or `nil` |
| `GetGear(id)`, `GetTodo(id)`, `GetShopping(id)` | items filtered for the player |
| `GetProgress(id)` | `{ gear = {...}, todo = {...}, shopping = {...} }` with entries `{ item, done, have, need, derivable }` |
| `GetSummary(id)` | `{ segmentId, done, total, percent, gear = {done,total}, todo = {...}, shopping = {...} }`; non-derivable entries are not counted |

## Planning context (`BracketCore.Context`, plain functions)

The planner does not follow the logged-in character. It works on the planning context, which starts on default values and changes only when a front-end sets it: the bracket is always a concrete value (the one for the player's level when the context is first used, else the lowest registered bracket, and it then stays), while class, faction and race default to Auto (`nil`), which uses the logged-in character's own value. A front-end can set a context so any character can plan for any segment (a level 3 for levels 35-39, a level 60 for another class). It is saved in `BracketCoreDB` and restored at login; a saved choice that no longer fits (for example a removed module) is ignored.

| Call | Purpose |
| --- | --- |
| `Set({ segmentId, class, faction, race })` | Replace the context. All fields optional (client tokens for traits). Returns `true`, or `false, err` and leaves state unchanged. |
| `Get()` | Copy of the current context. |
| `Reset()` | Back to the default values (`Defaults()`): the bracket for the player's level now, class, faction and race on Auto. |
| `Defaults()` | `{ segmentId }`: the bracket for the player's level, else the lowest registered. |
| `GetSegment()` | The segment being planned; `nil` only when no module is loaded. |
| `IsPreview(id)` | `true` when the segment or traits differ from the logged-in character, so progress is only a preview. |

The planner uses the context when no segment id is passed. For gear the planner also suggests items from lower brackets (`Config.GEAR_FROM_LOWER_BRACKETS`), nearest bracket first; an item in several brackets appears once, and every returned item carries `segmentId` (its bracket). To-do and shopping stay in the chosen bracket. `GetSummary` returns `preview`. `ResolveSegment(levelOrId)` maps a level or id to a segment.

## Planner page and minimap button

Core ships one shared planner (`BracketCore.Window` builds the controls, `BracketCore.Options` hosts them) as a page under Esc → Options → AddOns → PvP Brackets, plus a minimap button (`BracketCore.MinimapButton`), so the bracket modules do not each need UI. Any character can choose a bracket, class, faction and race (each with `<` / `>`; class, faction and race also have an Auto value that uses the logged-in character); the summary is marked as preview when it is not the character's own plan. Open it from the minimap button or `/bracket window`.

- Flags: `Config.UI_ENABLED`, `Config.MINIMAP_BUTTON_ENABLED`.
- The controls are a reusable component: `Window.Create(parent, y)` mounts a set in any frame and returns the instance (`:Refresh()`) and the next free y. All instances share `Context` and refresh together on `CONTEXT_CHANGED` / `STATE_CHANGED` (hidden hosts are skipped; call `instance:Refresh()` when the host is shown).
- Hosts: `Window.RegisterHost(name, open, priority)` registers a place that can show the planner (Options is the built-in host, priority 0). `Window.Open()` uses the highest priority host that opens, so a future main window can register with a higher priority and take over the minimap button and `/bracket window`.
- `Context.Cycle(field, step)` moves one field to its next or previous value; the window uses it, and a front-end can too. Fields: `segmentId`, `class`, `faction`, `race`.
- The minimap button starts at the bottom left; its dragged position is saved in `BracketCoreDB`.
- Skyborne races are not selectable yet; their `UnitRace` tokens are unverified.

## Events

`RegisterCallback(event, fn)` returns `fn`; `UnregisterCallback(event, fn)`. A failing subscriber never breaks the others.

| Event | Arguments | When |
| --- | --- | --- |
| `SEGMENT_REGISTERED` | `segment` | a segment was accepted |
| `SEGMENT_CHANGED` | `segment or nil, level` | `PLAYER_LEVEL_UP` moved the player into another segment |
| `CONTEXT_CHANGED` | `context` | `Context.Set` or `Reset` changed the planning context |
| `STATE_CHANGED` | none | level up, equipment, bag or quest log change; re-read `GetProgress` |

## Shared helpers

- `Print(message)` writes to chat with the PvP Brackets prefix.
- `T(key, ...)` formats a core locale string.
- `GameAPI` is the only code that calls the WoW client. Tests call `BracketCore.GameAPI:SetProvider(fake)`.

## Slash command

`/bracket` or `/bracket status` lists modules and the segment for your level. `/bracket summary [level|id]` prints planner progress for the current segment, or for the segment covering a level (for example `/bracket summary 37`).
