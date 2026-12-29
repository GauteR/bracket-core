-- Pure Lua tests for the planning window logic: Context.Cycle, labels, minimap maths and a UI smoke test.
-- Run: lua tests/test_ui.lua
local root = arg[0]:match("^(.*)[/\\]") or "."
local t = dofile(root .. "/_load.lua").new(arg[0])
local assert_eq = t.assert_eq

-- Permissive frame stub: every method returns another stub; SetScript keeps handlers.
local function stub()
  local self = { scripts = {} }
  return setmetatable(self, {
    __index = function(obj, key)
      if key == "IsShown" then
        return function(o) return o.shown == true end
      end
      if key == "Show" then
        return function(o) o.shown = true end
      end
      if key == "Hide" then
        return function(o) o.shown = false end
      end
      if key == "IsVisible" then
        return function() return true end
      end
      if key == "bz" then
        return nil -- Blazon keeps its own state here; nothing before it is attached
      end
      if key == "SetScript" then
        return function(o, name, fn) o.scripts[name] = fn end
      end
      return function() return stub() end
    end,
  })
end
UIParent = stub()
Minimap = stub()
UISpecialFrames = {}
tinsert = table.insert
t.install_frames(stub)

local Core = t.load_core()
Core.Config.LOCK_FACTION = false -- the unlocked behaviour is covered here; see test_context for the lock

local function segment(id, min, max)
  return { id = id, addon = "bracket-" .. id, minLevel = min, maxLevel = max, gear = {}, todo = {}, shopping = {} }
end
Core:RegisterSegment(segment("14", 10, 14))
Core:RegisterSegment(segment("19", 15, 19))
Core:RegisterSegment(segment("39", 35, 39))

local state = { level = 3, class = "WARRIOR", faction = "Alliance", race = "Human" }
Core.GameAPI:SetProvider({
  GetLevel = function() return state.level end,
  GetClass = function() return state.class end,
  GetFaction = function() return state.faction end,
  GetRace = function() return state.race end,
})

-- Cycle: the bracket always has a value and wraps between brackets only.
assert_eq(Core.Context.Get().segmentId, "14", "starts on the default bracket")
assert_eq((Core.Context.Cycle("segmentId", 1)), true, "cycle bracket forward")
assert_eq(Core.Context.Get().segmentId, "19", "second bracket")
Core.Context.Cycle("segmentId", 1)
assert_eq(Core.Context.Get().segmentId, "39", "third bracket")
Core.Context.Cycle("segmentId", 1)
assert_eq(Core.Context.Get().segmentId, "14", "wraps to the first bracket, not to Auto")
Core.Context.Cycle("segmentId", -1)
assert_eq(Core.Context.Get().segmentId, "39", "backwards from the first goes to the last bracket")

-- Faction and race stay consistent.
Core.Context.Reset()
Core.Context.Cycle("race", 1)
assert_eq(Core.Context.Get().race, "Dwarf", "race starts as the character's own (Human) and cycles to the next")
Core.Context.Cycle("faction", 1)
assert_eq(Core.Context.Get().faction, "Alliance", "faction chosen")
assert_eq(Core.Context.Get().race, "Dwarf", "matching race kept")
Core.Context.Cycle("faction", 1)
assert_eq(Core.Context.Get().faction, "Horde", "faction switched")
assert_eq(Core.Context.Get().race, "Orc", "race of the other faction replaced by that faction's first race")
Core.Context.Cycle("race", 1)
assert_eq(Core.Context.Get().race, "Scourge", "races are limited to the chosen faction")
assert_eq(Core.Traits.FactionOfRace("Troll"), "Horde", "FactionOfRace")
assert_eq(Core.Traits.FactionOfRace("Nope"), nil, "FactionOfRace unknown")

-- Class cycles through the known classes.
Core.Context.Reset()
Core.Context.Cycle("class", 1)
assert_eq(Core.Context.Get().class, "PALADIN", "class starts as the character's own (Warrior) and cycles to the next")
assert_eq((select(2, Core.Context.Cycle("nope", 1))), "nothing to choose for nope", "unknown field is rejected")

-- Labels.
assert_eq(Core.Window.FormatValue("class", nil), "Auto (my character)", "nil shows auto")
assert_eq(Core.Window.FormatValue("segmentId", "39"), "Levels 35-39", "bracket label shows its range")
assert_eq(Core.Window.FormatValue("class", "MAGE"), "MAGE", "plain value")

-- Minimap maths.
local MB = Core.MinimapButton
local x, y = MB.OffsetFromAngle(0, 80)
assert_eq(math.floor(x + 0.5), 80, "angle 0 is to the right")
assert_eq(math.floor(y + 0.5), 0, "angle 0 has no vertical offset")
assert_eq(math.floor(MB.AngleFromOffset(0, 10) + 0.5), 90, "straight up is 90 degrees")
assert_eq(math.floor(MB.AngleFromOffset(-10, -10) + 0.5), 225, "bottom left is 225 degrees")

-- Options panel hosts the controls: builds once, registers once, opens the category.
local registered, opened = 0, nil
local category = { ID = 42, GetID = function(self) return self.ID end }
SettingsPanel = {
  shown = false,
  IsShown = function(self) return self.shown end,
  GetCurrentCategory = function(self) return self.current end,
}
Settings = {
  RegisterCanvasLayoutCategory = function()
    registered = registered + 1
    return category
  end,
  RegisterAddOnCategory = function() end,
  OpenToCategory = function(id)
    opened = id
    SettingsPanel.shown = true
    SettingsPanel.current = (id == 42 or id == Core.Options.categoryName or id == category) and category or { ID = 1 }
  end,
}
assert_eq(Core.Options:Open(), false, "Open fails before the panel is registered")
Core.Options:Initialize()
Core.Options:Initialize()
assert_eq(registered, 1, "panel registered exactly once")
assert_eq(category.ID, 42, "the category ID is left intact")
assert_eq(#Core.Options.controls.rows, 4, "controls have a row per field")
assert_eq(Core.Options:Open(), true, "Open succeeds once registered")
assert_eq(SettingsPanel.current, category, "Open lands on our page")
local list = Core.Options.CollectOpenCandidates(42, category, "PvP Brackets Core")
assert_eq(list[1], "PvP Brackets Core", "panel name is tried first")
assert_eq(list[2], 42, "category ID is tried next, without duplicates")
assert_eq(list[3], category, "category object last")
Core.Context.Set({ segmentId = "39" })
Core.Window:RefreshAll()

-- The controls can be mounted in several hosts; all share the context and stay in sync.
local hostA, hostB = stub(), stub()
local a = Core.Window.Create(hostA, -10)
local b, nextY = Core.Window.Create(hostB, -10)
assert_eq(#a.rows, 4, "a second host gets its own rows")
assert_eq(nextY < -10, true, "Create reports the next free y")
assert_eq(a.rows[1].value ~= b.rows[1].value, true, "instances do not share widgets")
-- Read-only mode (the Options page): values and summary, but no buttons to set anything.
local buttons = 0
local realCreateFrame = CreateFrame
CreateFrame = function(kind, ...)
  if kind == "Button" then buttons = buttons + 1 end
  return realCreateFrame(kind, ...)
end
local editable = Core.Window.Create(stub(), -10)
local editableButtons = buttons
buttons = 0
local readOnly = Core.Window.Create(stub(), -10, { readOnly = true })
CreateFrame = realCreateFrame
assert_eq(editableButtons > 0, true, "the editable controls have buttons")
assert_eq(buttons, 0, "read-only controls have no buttons")
assert_eq(#readOnly.rows, #editable.rows, "read-only controls show the same fields")
assert_eq(type(readOnly.summaryValues.progress), "table", "read-only controls still show the summary")
local noSummary = Core.Window.Create(stub(), -10, { readOnly = true, summary = false })
assert_eq(#noSummary.rows, #editable.rows, "summary = false keeps the same fields")
assert_eq(noSummary.summaryValues.progress, nil, "summary = false leaves out the summary rows")
assert_eq(noSummary.note, nil, "summary = false leaves out the note")
noSummary:Refresh()
local seen = {}
a.rows[1].value.SetText = function(_, text) seen.a = text end
b.rows[1].value.SetText = function(_, text) seen.b = text end
Core.Context.Set({ segmentId = "14" })
assert_eq(seen.a, "Levels 10-14", "host A follows a context change")
assert_eq(seen.b, "Levels 10-14", "host B follows the same change")
hostB.shown = false
hostB.IsVisible = function() return false end
seen = {}
Core.Context.Set({ segmentId = "39" })
assert_eq(seen.a, "Levels 35-39", "visible host refreshes")
assert_eq(seen.b, nil, "a hidden host is skipped until it refreshes itself")
b:Refresh()
assert_eq(seen.b, "Levels 35-39", "a host can refresh itself when shown")

-- Hosts: the highest priority opens first, a failing host falls through to the next.
local order = {}
Core.Window.RegisterHost("main", function() order[#order + 1] = "main"; return false, "UI_OPEN_MANUALLY" end, 10)
local okHost = Core.Window.Open()
assert_eq(okHost, true, "Open succeeds through the options host when the main host fails")
assert_eq(order[1], "main", "the higher priority host is tried first")
Core.Window.RegisterHost("main", function() order[#order + 1] = "main2"; return true end, 10)
order = {}
assert_eq(Core.Window.Open(), true, "a working main host opens the planner")
assert_eq(order[1], "main2", "re-registering a host replaces it")
assert_eq(order[2], nil, "lower priority hosts are not opened when a higher one works")
Core.Window.RegisterHost("main", function() return false, "OPTIONS_OPEN_FAILED" end, -5)
Core.Options.registered = false
local _, why2 = Core.Window.Open()
assert_eq(why2, "OPTIONS_OPEN_FAILED", "the last failure reason is reported")
Core.Options.registered = true
Core.Window.RegisterHost("main", function() return false end, -5)

-- Feature flag and slash.
local printed = {}
Core.Print = function(_, line) printed[#printed + 1] = line end
opened = nil
Core:HandleSlash("window")
assert_eq(SettingsPanel.current, category, "/bracket window opens the planner page")
Core.Options.registered = false
Core:HandleSlash("window")
assert_eq(printed[#printed], Core:T("UI_DISABLED"), "slash explains when the planner is unavailable")
Core.Options.registered = true

-- Minimap button is created on login when enabled.
MB:Initialize()
assert_eq(MB.button ~= nil, true, "minimap button created")
assert_eq(MB.angle, MB.DEFAULT_ANGLE, "starts at the default angle")

-- Minimap radius follows the minimap size; square minimaps put the button on the edge.
assert_eq(MB.RadiusFor(140), 80, "default minimap width gives the classic radius")
assert_eq(MB.RadiusFor(200), 110, "a larger minimap moves the button outwards")
assert_eq(MB.RadiusFor(nil), 80, "unknown width falls back to the default radius")
local sx, sy = MB.OffsetFromAngle(45, 80, true)
assert_eq(math.floor(sx + 0.5), 80, "square minimap: diagonal reaches the corner (x)")
assert_eq(math.floor(sy + 0.5), 80, "square minimap: diagonal reaches the corner (y)")
local rx = MB.OffsetFromAngle(45, 80, false)
assert_eq(math.floor(rx + 0.5), 57, "round minimap: diagonal stays on the circle")

-- Open reports where to click when no attempt lands on our page.
Core.Options.registered = true
SettingsPanel.shown = false
Settings.OpenToCategory = function() error("no such category") end
ShowUIPanel = function() SettingsPanel.shown = true end
local okOpen, why = Core.Options:Open()
assert_eq(okOpen, false, "Open reports failure when every attempt fails")
assert_eq(why, "UI_OPEN_MANUALLY", "but the Settings panel is opened and the user is told where to click")
Settings.OpenToCategory = function()
  SettingsPanel.shown = true
  SettingsPanel.current = { ID = 1 }
end
okOpen, why = Core.Options:Open()
assert_eq(why, "UI_OPEN_MANUALLY", "Settings shown on another page is reported, not hidden")

-- Persistence: context and minimap angle go to BracketCoreDB and come back.
BracketCoreDB = nil
Core.Context.Reset()
Core.Context.Set({ segmentId = "39", class = "MAGE" })
assert_eq(BracketCoreDB.context.segmentId, "39", "context is saved on Set")
assert_eq(BracketCoreDB.context.class, "MAGE", "saved context keeps the class")
local saved = BracketCoreDB
Core.Context.Reset() -- clears state and saved context
assert_eq(BracketCoreDB.context.class, "WARRIOR", "Reset saves the character's own class again")
assert_eq(BracketCoreDB.context.segmentId ~= nil, true, "Reset saves the default bracket")
BracketCoreDB = saved
BracketCoreDB.context = { segmentId = "39", class = "MAGE" }
assert_eq(Core.Context.Restore(), true, "Restore applies the saved context")
assert_eq(Core.Context.Get().class, "MAGE", "restored class")
BracketCoreDB.context = { segmentId = "gone" }
Core.Context.Reset()
BracketCoreDB.context = { segmentId = "gone" }
assert_eq(Core.Context.Restore(), false, "a saved bracket that no longer exists is ignored")
assert_eq(Core.Context.Get().segmentId ~= "gone", true, "an ignored context falls back to a real bracket")
BracketCoreDB.minimapAngle = 100
MB.button = nil
MB:Initialize()
assert_eq(MB.angle, 100, "saved minimap angle is used")
Core.Config.PERSIST_ENABLED = false
BracketCoreDB = nil
Core.Context.Set({ segmentId = "14" })
assert_eq(BracketCoreDB, nil, "PERSIST_ENABLED=false writes nothing")
assert_eq(Core.Storage.Get("context"), nil, "PERSIST_ENABLED=false reads nothing")
Core.Config.PERSIST_ENABLED = true

t.finish()
