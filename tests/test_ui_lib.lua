-- Pure Lua tests for the shared UI library (UI/Lib): slots, stats, theme and a build smoke test.
-- Run: lua tests/test_ui_lib.lua
local root = arg[0]:match("^(.*)[/\\]") or "."
local t = dofile(root .. "/_load.lua").new(arg[0])
local assert_eq = t.assert_eq

-- Permissive frame stub: every method returns another stub; SetScript keeps handlers.
local function stub()
  local self = { scripts = {} }
  return setmetatable(self, {
    __index = function(obj, key)
      if key == "bz" then
        return nil -- Blazon keeps its own state here; nothing before it is attached
      end
      if key == "SetScript" then
        return function(o, name, fn) o.scripts[name] = fn end
      end
      if key == "GetFrameLevel" then
        return function() return 1 end
      end
      if key == "GetHeight" or key == "GetStringWidth" or key == "GetStringHeight" then
        return function() return 20 end
      end
      if key == "GetWidth" then
        return function() return 300 end
      end
      return function() return stub() end
    end,
  })
end
UIParent = stub()
UISpecialFrames = {}
t.install_frames(stub)
unpack = unpack or table.unpack

local Core = t.load_core()
local UI = Core.UI

-- Slot layout: every slot appears exactly once, all names have a locale string.
local seen, count = {}, 0
for _, group in pairs(UI.Slots.LAYOUT) do
  for _, id in ipairs(group) do
    seen[id] = (seen[id] or 0) + 1
    count = count + 1
  end
end
assert_eq(count, 19, "layout has 19 slots")
local unique = true
for _, n in pairs(seen) do
  if n ~= 1 then unique = false end
end
assert_eq(unique, true, "no slot is placed twice")
local named = true
for id in pairs(seen) do
  if Core:T(UI.Slots.NAMES[id]) == UI.Slots.NAMES[id] then named = false end
end
assert_eq(named, true, "every slot name has a locale string")

-- Slots.Index: first item per slot wins, invalid slots skipped.
local index = UI.Slots.Index({
  { id = "a", slot = 1, ref = 100 },
  { id = "b", slot = 1, ref = 101 },
  { id = "c", slot = 99, ref = 102 },
  { id = "d", ref = 103 },
  { id = "e", slot = 16, ref = 104 },
})
assert_eq(index[1].id, "a", "first item per slot wins")
assert_eq(index[99], nil, "invalid slot ignored")
assert_eq(index[16].id, "e", "weapon slot indexed")
assert_eq(next(UI.Slots.Index(nil)), nil, "nil items give an empty index")

-- Theme.
assert_eq(UI.Theme.QualityClass(3), "border-item-rare", "rare quality is the rare border")
assert_eq(UI.Theme.QualityClass(nil), UI.Theme.EMPTY_BORDER, "nil quality gives the empty border")
assert_eq(UI.Theme.QualityClass(99), UI.Theme.EMPTY_BORDER, "unknown quality gives the empty border")
assert_eq(UI.ClampZoom(5), 1, "zoom clamps high")
assert_eq(UI.ClampZoom(-1), 0, "zoom clamps low")

assert_eq(UI.DragFacing(0, 100, 100), 0, "no drag keeps the facing")
assert_eq(UI.DragFacing(1, 100, 50) < 1, true, "dragging left decreases the facing")
assert_eq(UI.DragFacing(1, 100, 150) > 1, true, "dragging right increases the facing")
assert_eq(UI.ZoomScale(0), 1, "no zoom keeps the default camera distance")
assert_eq(UI.ZoomScale(1) < 1, true, "full zoom moves the camera closer")
assert_eq(UI.ZoomScale(9), UI.ZoomScale(1), "zoom scale clamps")
assert_eq(UI.MODEL_BUTTONS, nil, "model has no buttons")

-- Item info is nil without the client API.
assert_eq(UI.GetItemInfo(123), nil, "GetItemInfo is nil without a client")
assert_eq(UI.GetItemStats(123), nil, "GetItemStats is nil without a client")

-- Stats.Sum.
local db = {
  [1] = { ITEM_MOD_STAMINA_SHORT = 5, ITEM_MOD_INTELLECT_SHORT = 3, RESISTANCE0_NAME = 20 },
  [2] = { ITEM_MOD_STAMINA_SHORT = 2, ITEM_MOD_SPIRIT_SHORT = 4 },
}
local totals, counted, unknown = UI.Stats.Sum({ 1, 2, 3 }, function(id) return db[id] end)
assert_eq(totals.stamina, 7, "stamina summed")
assert_eq(totals.intellect, 3, "intellect summed")
assert_eq(totals.spirit, 4, "spirit summed")
assert_eq(totals.armor, 20, "armor summed")
assert_eq(totals.strength, 0, "missing stat is zero")
assert_eq(counted, 2, "counted items")
assert_eq(unknown, 1, "unknown items counted")
local empty, c0, u0 = UI.Stats.Sum(nil, function() end)
assert_eq(empty.stamina + c0 + u0, 0, "nil list sums to zero")

-- More stats: first matching client key wins (no double counting), ranges, layout.
local more = {
  [10] = { ITEM_MOD_ATTACK_POWER_SHORT = 9, ITEM_MOD_CRIT_RATING_SHORT = 4, ITEM_MOD_CRIT_MELEE_RATING_SHORT = 4, RESISTANCE4_NAME = 1 },
  [11] = { ITEM_MOD_SPELL_POWER_SHORT = 15, ITEM_MOD_DODGE_RATING_SHORT = 3, RESISTANCE6_NAME = 2 },
  [12] = { ITEM_MOD_SPELL_DAMAGE_DONE_SHORT = 7, ITEM_MOD_SPELL_POWER_SHORT = 99 },
}
local mt = UI.Stats.Sum({ 10, 11, 12 }, function(id) return more[id] end)
assert_eq(mt.attackPower, 9, "attack power summed")
assert_eq(mt.crit, 4, "crit counted once when an item has two keys")
assert_eq(mt.spellDamage, 22, "spell power counts as spell damage; the specific key wins on an item with both")
assert_eq(mt.spellHealing, 114, "spell power counts as spell healing")
assert_eq(mt.dodge, 3, "dodge summed")
assert_eq(mt.resFrost, 1, "frost resistance")
assert_eq(mt.resArcane, 2, "arcane resistance")
assert_eq(mt.resFire, 0, "missing resistance is zero")
local lo, hi = UI.Stats.ParseDamageRange("16 - 25 Damage")
assert_eq(lo, 16, "damage range low")
assert_eq(hi, 25, "damage range high")
assert_eq(UI.Stats.ParseDamageRange("Speed 2.40"), nil, "non-damage line ignored")
assert_eq(UI.Stats.ParseDamageRange(nil), nil, "nil line ignored")
assert_eq(UI.Stats.FormatRange(16, 25), "16 - 25", "range text")
assert_eq(UI.Stats.FormatRange(nil, nil), "-", "unknown range text")
assert_eq(UI.GetWeaponDamage(1), nil, "weapon damage is nil without a tooltip")
local sections = UI.Stats.Describe(mt, { mainHand = { 16, 25 } })
local titles = {}
for _, section in ipairs(sections) do titles[#titles + 1] = section.title end
assert_eq(table.concat(titles, ","), "Primary Attributes,Weapons,Modifiers,Defense,Resistances", "stat sections in order")
assert_eq(sections[2].rows[1].label, "Main Hand", "weapons start with the main hand")
assert_eq(sections[2].rows[1].value, "16 - 25", "main hand range shown")
assert_eq(sections[2].rows[2].value, "-", "unknown ranged range")
assert_eq(sections[2].rows[3].value, "9", "attack power shown")
assert_eq(sections[3].rows[1].label, "Critical Strike rating", "crit is labelled as a rating")
assert_eq(sections[4].rows[3].label, "Armor", "defense ends with armor")
assert_eq(#sections[5].rows, 5, "five resistance rows")
assert_eq(sections[5].rows[1].icon ~= nil, true, "resistance rows have icons")
assert_eq(sections[1].rows[1].g, 0.6, "zero is grey")

-- Dropdown helpers and the context bar (needs a bracket and a logged-in character).
assert_eq(UI.DropDownListHeight(3), 3 * 22 + 4, "dropdown list height")
Core:RegisterSegment({ id = "14", addon = "bracket-14", minLevel = 10, maxLevel = 14, gear = {}, todo = {}, shopping = {} })
Core:RegisterSegment({ id = "19", addon = "bracket-19", minLevel = 15, maxLevel = 19, gear = {}, todo = {}, shopping = {} })
Core.GameAPI:SetProvider({
  GetLevel = function() return 12 end,
  GetClass = function() return "MAGE" end,
  GetFaction = function() return "Alliance" end,
  GetRace = function() return "Gnome" end,
})
Core.Context.Reset()
local Bar = UI.ContextBar
assert_eq(Bar.FormatValue("bracket", "14"), "Bracket: Levels 10-14", "bracket text")
assert_eq(Bar.FormatValue("race", nil), "Race: Auto", "race Auto text")
assert_eq(Bar.FormatValue("race", "NightElf"), "Race: Night Elf", "race text")
assert_eq(Bar.FormatValue("class", "WARLOCK"), "Class: Warlock", "class text")
local brackets = Bar.Entries("bracket", "14")
assert_eq(#brackets, 2, "bracket entries: the two brackets, no Auto")
assert_eq(brackets[1].text, "Levels 10-14", "first bracket entry")
assert_eq(brackets[1].selected, true, "current bracket marked")
assert_eq(brackets[2].selected, false, "other bracket not marked")
local raceEntries = Bar.Entries("race", nil)
assert_eq(#raceEntries, 5, "race entries: the four Alliance races plus Skyborne")
assert_eq(raceEntries[1].text, "Human", "first Alliance race")
assert_eq(Bar.Entries("race", "Gnome")[4].selected, true, "current race marked")
assert_eq(raceEntries[5].text, "Skyborne", "Skyborne listed for the Alliance")
local classEntries = Bar.Entries("class", "MAGE")
assert_eq(#classEntries, 9, "all nine classes are listed")
local enabled, disabledNames = 0, {}
for _, entry in ipairs(classEntries) do
  if entry.disabled then disabledNames[#disabledNames + 1] = entry.key else enabled = enabled + 1 end
end
assert_eq(enabled, 4, "a Gnome can play four classes")
assert_eq(#disabledNames, 5, "the other classes are disabled")
local function entryFor(key)
  for _, entry in ipairs(classEntries) do
    if entry.key == key then return entry end
  end
end
assert_eq(entryFor("DRUID").disabled, true, "Druid is disabled for a Gnome")
assert_eq(entryFor("MAGE").disabled, false, "Mage is enabled for a Gnome")
assert_eq(entryFor("MAGE").selected, true, "current class marked")
local druidEntries = Bar.Entries("class", "DRUID")
local druid
for _, entry in ipairs(druidEntries) do
  if entry.key == "DRUID" then druid = entry end
end
assert_eq(druid.disabled, false, "the current class is never disabled")
assert_eq((Bar.Choose("class", "WARLOCK")), true, "choosing a class")
assert_eq(Core.Context.Get().class, "WARLOCK", "class chosen")
assert_eq(Core.Context.Get().race, "Gnome", "the context starts with the character's own race")
Core.Context.Reset()
assert_eq(Core.Context.Get().class, "MAGE", "Reset picks the logged-in character's class")
Bar.Choose("bracket", "19")
assert_eq(Core.Context.Get().segmentId, "19", "bracket chosen")
Core.Context.Reset()
assert_eq(Core.Context.Get().segmentId, "14", "Reset returns to the bracket for the level")
Core:Print("") -- no chat frame in tests; must not fail

-- Build smoke test.
local view = UI.CreateCharacterFrame({
  name = "BracketTestFrame",
  title = "Test",
  tabs = { { key = "stats", icon = "x", label = "Stats" }, { key = "plan", icon = "y", label = "Plan" } },
})
assert_eq(type(view.lists.stats.Row), "function", "stat list built per tab")
assert_eq(view.tabs:Selected(), "stats", "first tab selected")
view.tabs:Select("plan")
assert_eq(view.tabs:Selected(), "plan", "tab switch")
assert_eq(view.tabs.buttons.plan.bz.state.locked, true, "the selected tab is highlighted")
assert_eq(view.tabs.buttons.stats.bz.state.locked, false, "the other tab is not")
assert_eq(UISpecialFrames[#UISpecialFrames], "BracketTestFrame", "Escape closes the window")
assert_eq(view.left.buttons[1].slotId, 1, "left column has the head slot")
assert_eq(view.right.buttons[14].slotId, 14, "right column has trinket 2")
assert_eq(view.bottom.buttons[16].slotId, 16, "bottom row has the main hand")
UI.SetSlotItems(view, { [1] = { itemId = 100, have = true } })
assert_eq(view.left.buttons[1].itemId, 100, "slot item set")
assert_eq(view.left.buttons[1].bz.classes:find("border-bracket-empty", 1, true) ~= nil, true,
  "an item whose info is not cached yet keeps the empty border")
UI.GetItemInfo = function() return { icon = "Interface\\Icons\\Foo", quality = 4 } end
UI.SetSlotItems(view, { [1] = { itemId = 100, have = false } })
assert_eq(view.left.buttons[1].bz.classes:find("border-item-epic", 1, true) ~= nil, true, "an epic item gets the epic border")
assert_eq(view.left.buttons[1].icon:GetTexture(), "Interface\\Icons\\Foo", "the slot shows the item icon")
assert_eq(view.left.buttons[1].icon.alpha, UI.Theme.MISSING_ALPHA, "a planned item is dimmed")
UI.SetSlotItems(view, {})
assert_eq(rawget(view.left.buttons[1], "itemId"), nil, "slot item cleared")
local list = view.lists.stats
list:Clear()
list:Section("General")
list:Row("Armor", "20")
list:Finish()
assert_eq(list.used, 2, "list rows used")
assert_eq(list.scroll.content:GetHeight(), 26 + 2 + 20 + 2, "Finish sets the scroll height to the rows")
list:Clear()
assert_eq(list.used, 0, "list cleared")

t.finish()
