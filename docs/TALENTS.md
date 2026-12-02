# Legacy talent point system (placeholder)

Goal: let a player's talent choices from the legacy point system be **read** from the character and/or **added** in the PvP Brackets UI, so plans, to-do and shopping lists can take talents into account.

## Current state

Only a stub exists: `BracketCore.Talents` in [`bracket-core/Talents.lua`](../bracket-core/Talents.lua), behind the feature flag `Config.TALENTS_ENABLED` (default `false`).

| API | Behaviour now |
| --- | --- |
| `Talents:IsEnabled()` | Follows `Config.TALENTS_ENABLED` |
| `Talents:Read()` | Returns `nil, "not implemented"` |
| `Talents:Add()` | Returns `false, "not implemented"` |

## Open questions (not researched yet)

- Which Forever client API exposes the legacy talent points (and does it work out of combat only)?
- Data shape: per class/tree, per talent id and rank? Needs a pure Lua representation that tests can use without the client.
- Add flow: manual entry in the UI, import from a string, or both?
- Persistence: SavedVariables are not reliable on Forever after a cold start, so a plan cannot depend on them alone (see the workspace `AGENTS.md`).

Use the `research` skill against primary sources before implementing, and keep the findings in this folder.
