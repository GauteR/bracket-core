-- Pure Lua tests for the planner: filtering, progress and summary from a fake game provider.
-- Run: lua tests/test_planner.lua
local root = arg[0]:match("^(.*)[/\\]") or "."
local t = dofile(root .. "/_load.lua").new(arg[0])
local assert_eq = t.assert_eq
local Core = t.load_core()

local segment = {
  id = "14", addon = "bracket-14", minLevel = 10, maxLevel = 14,
  gear = {
    { id = "helm", kind = "item", ref = 100, slot = 1 },
    { id = "wand", kind = "item", ref = 101, slot = 18, classes = { "MAGE", "PRIEST" } },
  },
  todo = {
    { id = "q1", kind = "quest", ref = 500 },
    { id = "note", kind = "custom", note = "Visit the vendor" },
    { id = "horde-q", kind = "quest", ref = 501, factions = { "Horde" } },
  },
  shopping = {
    { id = "potion", kind = "item", ref = 200, qty = 5 },
  },
}
assert_eq((Core:RegisterSegment(segment)), true, "segment with content registers")

local state = {
  level = 12, class = "WARRIOR", faction = "Alliance", race = "Human",
  equipped = { [1] = 100 }, counts = { [200] = 3 }, quests = { [500] = true },
}
Core.GameAPI:SetProvider({
  GetLevel = function() return state.level end,
  GetClass = function() return state.class end,
  GetFaction = function() return state.faction end,
  GetRace = function() return state.race end,
  GetEquippedItemId = function(slot) return state.equipped[slot] end,
  GetItemCount = function(id) return state.counts[id] end,
  IsQuestCompleted = function(id) return state.quests[id] end,
})

assert_eq(Core.Planner.GetActiveSegment().id, "14", "active segment from level")
assert_eq(#Core.Planner.GetGear(), 1, "class filter drops the mage wand for a warrior")
assert_eq(#Core.Planner.GetTodo(), 2, "faction filter drops the Horde quest for Alliance")

local progress = Core.Planner.GetProgress()
assert_eq(progress.gear[1].done, true, "equipped helm is done")
assert_eq(progress.todo[1].done, true, "completed quest is done")
assert_eq(progress.todo[2].derivable, false, "custom entry is not derivable")
assert_eq(progress.shopping[1].have, 3, "shopping have from item count")
assert_eq(progress.shopping[1].done, false, "3 of 5 potions is not done")

local summary = Core.Planner.GetSummary()
assert_eq(summary.done, 2, "summary done counts gear + quest")
assert_eq(summary.total, 3, "summary total skips the custom entry")
assert_eq(summary.percent, 66, "summary percent is floored")

state.counts[200] = 5
assert_eq(Core.Planner.GetSummary("14").shopping.done, 1, "shopping done once quantity is reached")

local lines = Core:GetSummaryLines()
assert_eq(lines[1], "Levels 10-14 progress: 3/3 (100%)", "summary header line")

-- Unknown traits never exclude.
state.class, state.faction = nil, nil
Core.Context.Reset() -- the context picked the class earlier; an unknown client class leaves it unset
assert_eq(#Core.Planner.GetGear(), 2, "unknown class keeps class-restricted items")

-- No segment / disabled planner.
local result, err = Core.Planner.GetSummary("99")
assert_eq(result, nil, "no summary for an unknown bracket")
assert_eq(err, "no matching bracket", "no-bracket message")
state.level = 40
assert_eq(Core.Planner.GetSummary().segmentId, "14", "the default bracket stays when the player outlevels it")
Core.Config.PLANNER_ENABLED = false
assert_eq(select(2, Core.Planner.GetGear("14")), "planner is disabled", "planner flag disables lists")

-- A failing provider call degrades to nil/defaults instead of raising.
Core.Config.PLANNER_ENABLED = true
Core.GameAPI:SetProvider({ GetLevel = function() error("boom") end })
assert_eq(Core.GameAPI:GetLevel(), nil, "pcall guard swallows provider errors")
assert_eq(Core.GameAPI:GetItemCount(1), 0, "missing provider function gives count 0")

t.finish()
