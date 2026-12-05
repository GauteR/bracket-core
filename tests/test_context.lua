-- Pure Lua tests for the planning context: planning for another segment or character.
-- Run: lua tests/test_context.lua
local root = arg[0]:match("^(.*)[/\\]") or "."
local t = dofile(root .. "/_load.lua").new(arg[0])
local assert_eq = t.assert_eq
local Core = t.load_core()

local function segment(id, min, max, extra)
  local def = { id = id, addon = "bracket-" .. id, minLevel = min, maxLevel = max, gear = {}, todo = {}, shopping = {} }
  for k, v in pairs(extra or {}) do def[k] = v end
  return def
end

Core:RegisterSegment(segment("14", 10, 14))
Core:RegisterSegment(segment("24", 20, 24, {
  gear = {
    { id = "belt", kind = "item", ref = 200, slot = 6 },
    { id = "shared", kind = "item", ref = 201, slot = 8 },
  },
}))
Core:RegisterSegment(segment("39", 35, 39, {
  gear = {
    { id = "helm", kind = "item", ref = 100, slot = 1 },
    { id = "cloak", kind = "item", ref = 101, slot = 15 },
    { id = "wand", kind = "item", ref = 102, slot = 18, classes = { "MAGE" } },
    { id = "shared", kind = "item", ref = 201, slot = 8 },
  },
}))

local state = { level = 3, class = "WARRIOR", faction = "Alliance", race = "Human" }
Core.GameAPI:SetProvider({
  GetLevel = function() return state.level end,
  GetClass = function() return state.class end,
  GetFaction = function() return state.faction end,
  GetRace = function() return state.race end,
})

-- The bracket is a concrete default: the lowest registered one when the player has none.
assert_eq(Core.Context.Defaults().segmentId, "14", "default bracket for a level 3 is the lowest registered")
assert_eq(Core.Context.GetSegment().id, "14", "the context starts on the default bracket")
assert_eq(Core.Context.Get().segmentId, "14", "Get always carries a bracket")
state.level = 22
assert_eq(Core.Context.GetSegment().id, "14", "the bracket does not follow the player when levelling")
Core.Context.Reset()
assert_eq(Core.Context.GetSegment().id, "24", "Reset picks the bracket for the player's level at that moment")
state.level = 3
Core.Context.Reset()
assert_eq(Core.Context.IsPreview(), true, "a bracket above the player's own is a preview")
assert_eq(select(2, Core.Planner.GetGear("99")), "no matching bracket", "an unknown bracket has no plan")

-- Level 3 plans for 35-39.
assert_eq((Core.Context.Set({ segmentId = "39" })), true, "choose segment 39")
assert_eq(Core.Context.GetSegment().id, "39", "context segment is used")
assert_eq(#Core.Planner.GetGear(), 4, "warrior sees 3 gear items of 35-39 (no mage wand) plus the belt from 20-24")
assert_eq(Core.Planner.GetSummary().preview, true, "other segment is flagged as preview")

-- Gear also comes from lower brackets, nearest first, and is tagged with its bracket.
local gear = Core.Planner.GetGear()
assert_eq(gear[1].segmentId, "39", "own bracket first")
assert_eq(gear[#gear].segmentId, "24", "lower bracket last")
local sharedCount = 0
for _, item in ipairs(gear) do
  if item.ref == 201 then
    sharedCount = sharedCount + 1
    assert_eq(item.segmentId, "39", "an item in two brackets is suggested once, from the nearest")
  end
end
assert_eq(sharedCount, 1, "no duplicate suggestions")
assert_eq(#Core.Planner.GetGear("14"), 0, "the lowest bracket has nothing below it")
assert_eq(#Core.Planner.GetGear("24"), 2, "bracket 24 sees its own gear")
assert_eq(#Core.Planner.GetTodo("39"), 0, "only gear is pulled from lower brackets")
Core.Config.GEAR_FROM_LOWER_BRACKETS = false
assert_eq(#Core.Planner.GetGear(), 3, "flag off: own bracket only")
Core.Config.GEAR_FROM_LOWER_BRACKETS = true

-- Another class.
assert_eq((Core.Context.Set({ segmentId = "39", class = "MAGE" })), true, "set class")
assert_eq(#Core.Planner.GetGear(), 5, "mage also sees the wand")

-- A level 60 plans for another character: no segment of its own, still works.
state.level = 60
assert_eq(Core.Context.GetSegment().id, "39", "chosen segment wins over player level")
assert_eq(Core.Context.IsPreview(), true, "different segment and class is a preview")

-- Auto for class, faction and race uses the logged-in character.
assert_eq((Core.Context.Set({ class = "WARRIOR" })), true, "context with only the player's own class")
assert_eq(Core.Context.GetSegment().id, "14", "a missing bracket is filled with the default")
assert_eq(Core.Context.IsPreview(), true, "level 60 planning bracket 14 is a preview")
state.level = 12
assert_eq(Core.Context.IsPreview(), false, "player's own class and bracket is not a preview")

-- Validation leaves state unchanged.
Core.Context.Set({ segmentId = "39" })
local ok, err = Core.Context.Set({ segmentId = "99" })
assert_eq(ok, false, "unknown segment rejected")
assert_eq(err, "unknown segment '99'", "unknown segment message")
assert_eq(Core.Context.Get().segmentId, "39", "state kept after rejected Set")
assert_eq((Core.Context.Set({ class = "" })), false, "empty trait rejected")

-- Event and reset.
local fired
Core:RegisterCallback("CONTEXT_CHANGED", function(ctx) fired = ctx end)
Core.Context.Set({ segmentId = "14" })
assert_eq(fired.segmentId, "14", "CONTEXT_CHANGED carries the new context")
Core.Context.Reset()
assert_eq(fired.segmentId, "14", "Reset fires with the default bracket")
assert_eq(fired.class, nil, "Reset puts class back to Auto")
assert_eq(Core.Context.Get().class, nil, "Reset clears the other choices")

-- Slash and resolving.
assert_eq(Core:ResolveSegment("37").id, "39", "level resolves to its segment")
assert_eq(Core:ResolveSegment("14").id, "14", "level 14 resolves to 10-14")
assert_eq(Core:ResolveSegment("nope"), nil, "unknown value resolves to nil")
local printed = {}
Core.Print = function(_, line) printed[#printed + 1] = line end
state.level = 60
Core:HandleSlash("summary 37")
assert_eq(printed[#printed - 3]:find("Levels 35-39", 1, true) ~= nil, true, "summary for another level is printed")
assert_eq(printed[#printed - 3]:find("preview", 1, true) ~= nil, true, "summary is marked as preview")
Core:HandleSlash("summary nope")
assert_eq(printed[#printed], "unknown segment 'nope'", "bad summary argument is reported")

t.finish()
