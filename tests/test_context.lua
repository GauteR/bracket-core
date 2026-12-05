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

-- A context without class or race gets the logged-in character's (picked once).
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
assert_eq(fired.class, "WARRIOR", "Reset puts class back to the logged-in character's")
assert_eq(fired.race, "Human", "Reset puts race back to the logged-in character's")
-- Defaults are picked once: another character logging in does not change the saved choice.
state.class, state.race = "MAGE", "Gnome"
assert_eq(Core.Context.Get().class, "WARRIOR", "class does not follow the logged-in character")
assert_eq(Core.Context.IsPreview(), true, "a class that differs from the character's is a preview")
Core.Context.Reset()
assert_eq(Core.Context.Get().class, "MAGE", "Reset (Auto) picks the current character's class")
assert_eq(Core.Context.Get().race, "Gnome", "Reset (Auto) picks the current character's race")
state.class, state.race = "WARRIOR", "Human"
state.level = 12
-- An unknown client token is not stored as a choice.
state.class, state.race = "DEATHKNIGHT", "Worgen"
Core.Context.Reset()
assert_eq(Core.Context.Get().class, nil, "unknown class is not stored")
assert_eq(Core.Context.Get().race, nil, "unknown race is not stored")
state.class, state.race = "WARRIOR", "Human"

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

-- The faction is locked to the logged-in character (Config.LOCK_FACTION, on by default).
state.level, state.faction, state.race, state.class = 22, "Horde", "Orc", "SHAMAN"
Core.Context.Reset()
assert_eq(Core.Config.LOCK_FACTION, true, "faction lock is on by default")
local lockedOk, lockedErr = Core.Context.Cycle("faction", 1)
assert_eq(lockedOk, false, "the faction cannot be cycled")
assert_eq(lockedErr, "the faction is always your character's faction", "lock message")
assert_eq((Core.Context.Set({ segmentId = "24", faction = "Alliance" })), true, "a faction in Set is accepted but ignored")
assert_eq(Core.Context.Get().faction, nil, "the faction stays Auto")
local _, faction = Core.Context.GetTraits()
assert_eq(faction, "Horde", "traits use the logged-in faction")
local races = Core.Context.Options("race")
assert_eq(#races, 5, "races are limited to the logged-in faction (four Horde races plus Skyborne)")
assert_eq(races[1], "Orc", "first Horde race")
local raceOk, raceErr = Core.Context.Set({ segmentId = "24", race = "Human" })
assert_eq(raceOk, false, "a race of the other faction is rejected")
assert_eq(raceErr, "race Human belongs to the other faction", "race rejection message")
assert_eq((Core.Context.Set({ segmentId = "24", race = "Troll" })), true, "a race of the own faction is accepted")
assert_eq((Core.Context.Set({ segmentId = "24", race = "Skyborne" })), true, "Skyborne is accepted for the Horde")
assert_eq(Core.Traits.RaceInFaction("Skyborne", "Alliance"), true, "Skyborne is also an Alliance race")
assert_eq(Core.Traits.RaceInFaction("Orc", "Alliance"), false, "Orc is not an Alliance race")
state.faction = "Alliance"
assert_eq((Core.Context.Set({ segmentId = "24", race = "Skyborne" })), true, "Skyborne is accepted for the Alliance")
state.faction = "Horde"
Core.Context.Set({ segmentId = "24", race = "Troll" })
assert_eq(Core.Context.IsPreview("24"), true, "a different race still makes the plan a preview")
Core.Context.Set({ segmentId = "24", race = "Orc" })
assert_eq(Core.Context.IsPreview("24"), false, "own race, class and bracket is not a preview")
assert_eq(#Core.Context.Options("class"), 5, "classes are limited to what an Orc can play")
local T = Core.Traits
assert_eq(T.ClassAllowed("Dwarf", "SHAMAN", "Alliance"), true, "Dwarf can be a Shaman")
assert_eq(T.ClassAllowed("Scourge", "PALADIN", "Horde"), true, "Undead can be a Paladin")
assert_eq(T.ClassAllowed("Skyborne", "SHAMAN", "Alliance"), true, "Skyborne Alliance can be a Shaman")
assert_eq(T.ClassAllowed("Skyborne", "MAGE", "Alliance"), true, "Skyborne Alliance can be a Mage")
assert_eq(T.ClassAllowed("Skyborne", "MAGE", "Horde"), false, "Skyborne Horde cannot be a Mage")
assert_eq(T.ClassAllowed("Skyborne", "SHAMAN", "Horde"), true, "Skyborne Horde can be a Shaman")
assert_eq(T.ClassAllowed("Skyborne", "WARLOCK", "Alliance"), false, "Skyborne cannot be a Warlock")
assert_eq(T.ClassAllowed("Human", "DRUID", "Alliance"), false, "Human cannot be a Druid")
assert_eq(T.ClassAllowed("Nope", "DRUID", "Alliance"), true, "an unknown race allows every class")
assert_eq(#T.ClassesFor("Gnome", "Alliance"), 4, "Gnome classes")
-- Choosing a race that cannot play the chosen class gives that race's first class.
Core.Context.Set({ segmentId = "24", race = "Orc", class = "SHAMAN" })
Core.Context.Choose("race", "Troll")
assert_eq(Core.Context.Get().class, "SHAMAN", "the class is kept when the new race can play it")
Core.Context.Set({ segmentId = "24", race = "Orc", class = "WARLOCK" })
Core.Context.Choose("race", "Troll")
assert_eq(Core.Context.Get().class, "WARRIOR", "the class becomes the new race's first class when it cannot be kept")
Core.Context.Set({ segmentId = "24", race = "Troll", class = "WARRIOR" })
Core.Context.Cycle("race", 1)
assert_eq(Core.Context.Get().race, "Skyborne", "race cycles on")
-- A combination our table does not know is never forced on anyone and stays listed.
Core.Context.Set({ segmentId = "24", race = "Orc", class = "PRIEST" })
assert_eq(Core.Context.Get().class, "PRIEST", "an unlisted combination can still be the context")
local listed = false
for _, c in ipairs(Core.Context.Options("class")) do
  if c == "PRIEST" then listed = true end
end
assert_eq(listed, true, "the current class stays in the list")
Core.Context.Set({ segmentId = "24", race = "Troll", class = "SHAMAN" })
assert_eq(#Core.Context.Options("segmentId"), 3, "all brackets are offered")

t.finish()
