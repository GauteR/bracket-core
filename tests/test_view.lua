-- Pure Lua tests for the character view (no client; the UI library is faked).
-- Run: lua tests/test_view.lua

local root = arg[0]:match("^(.*)[/\\]") or "."
local base = root .. "/../bracket-core/"
local failures = 0

local function assert_eq(actual, expected, message)
  if actual ~= expected then
    failures = failures + 1
    print(string.format("FAIL: %s\n  expected: %s\n  actual:   %s", message, tostring(expected), tostring(actual)))
  else
    print("PASS: " .. message)
  end
end

-- 1. No UI library: loading the view must not fail and must not install anything.
BracketCore = { Config = { ENABLED = true, UI_ENABLED = true } }
SlashCmdList = {}
dofile(base .. "UI/CharacterView.lua")
local View = BracketCore.View
assert_eq(View.IsAvailable(), false, "view unavailable without the UI library")
assert_eq(select(2, View.Open()), "UI_DISABLED", "open reports UI_DISABLED without the library")

-- 2. Pure helpers.
local valid = function(slot) return slot ~= nil and slot >= 1 and slot <= 19 end
local entries = View.SlotEntries({
  { item = { kind = "item", ref = 100, slot = 1 }, done = true },
  { item = { kind = "item", ref = 101, slot = 1 }, done = false },
  { item = { kind = "item", ref = 102, slot = 16 }, done = false },
  { item = { kind = "quest", ref = 7, slot = 5 }, done = true },
  { item = { kind = "item", ref = 103, slot = 99 }, done = true },
  { item = { kind = "item", ref = 104 }, done = true },
}, valid)
assert_eq(entries[1].itemId, 100, "first item per slot wins")
assert_eq(entries[1].have, true, "have follows progress")
assert_eq(entries[16].have, false, "missing item is not equipped")
assert_eq(entries[5], nil, "quests do not fill slots")
assert_eq(entries[99], nil, "invalid slot skipped")
assert_eq(next(View.SlotEntries(nil, valid)), nil, "nil progress gives no entries")
local ids = View.PlannedItemIds(entries)
assert_eq(#ids, 2, "two planned items")
assert_eq(ids[1], 100, "planned ids sorted")

local noInfo = function() return nil end
assert_eq(View.EntryLabel({ kind = "item", ref = 5, note = "Nice sword" }, noInfo), "Nice sword", "note wins")
assert_eq(View.EntryLabel({ kind = "item", ref = 5 }, function() return { name = "Sword" } end), "Sword", "client name used")
assert_eq(View.EntryLabel({ kind = "item", ref = 5 }, noInfo), "item 5", "falls back to the id")
assert_eq(View.EntryLabel({ kind = "quest", ref = 9 }, noInfo), "quest 9", "quest label")
assert_eq(View.EntryLabel({ kind = "custom", id = "c1" }, noInfo), "c1", "custom label is the id")

local weaponRanges = View.WeaponRanges({ [16] = { itemId = 102 }, [18] = { itemId = 7 } }, function(id)
  return id == 102 and { 16, 25 } or nil
end)
assert_eq(weaponRanges.mainHand[2], 25, "main hand damage range")
assert_eq(weaponRanges.ranged, nil, "unknown ranged damage stays nil")
assert_eq(View.WeaponRanges({}, function() error("not called") end).mainHand, nil, "no weapon, no lookup")

local function stub()
  local self = { scripts = {} }
  return setmetatable(self, {
    __index = function(_, key)
      return function() return stub() end
    end,
  })
end
local frameShown = false
local fakeFrame = {
  IsShown = function() return frameShown end,
  Show = function() frameShown = true end,
  Hide = function() frameShown = false end,
  SetScript = function() end,
}
local slotCalls, hostName, hostPriority, progressSegment, describedRanges = 0, nil, nil, nil, nil
local lists = {}
local function fakeList()
  local l = { rows = 0, sections = 0 }
  function l:Clear() self.rows, self.sections = 0, 0 end
  function l:Section() self.sections = self.sections + 1 end
  function l:Row() self.rows = self.rows + 1 end
  function l:Finish() end
  return l
end
lists.stats, lists.plan = fakeList(), fakeList()
BracketCore = {
  Config = { ENABLED = true, UI_ENABLED = true },
  T = function(_, key) return key end,
  RegisterCallback = function() end,
  Window = { RegisterHost = function(name, _, priority) hostName, hostPriority = name, priority end },
  Planner = {
    GetProgress = function(segmentId)
      progressSegment = segmentId
      return {
        gear = { { item = { kind = "item", ref = 100, slot = 1 }, done = true, have = 1, need = 1 } },
        todo = {},
        shopping = { { item = { kind = "item", ref = 200 }, done = false, have = 1, need = 5 } },
      }
    end,
  },
  Context = {
    IsPreview = function() return true end,
    GetSegment = function() return { id = "19" } end,
  },
  UI = {
    Slots = { IsValid = valid },
    Stats = {
      Sum = function() return { stamina = 5 }, 1, 0 end,
      Describe = function(totals, ranges)
        describedRanges = ranges
        return { { title = "A", rows = { { label = "x", value = "1" } } }, { title = "B", rows = { { label = "y", value = "2", icon = "i" } } } }
      end,
    },
    GetWeaponDamage = function(itemId) return itemId == 102 and { 16, 25 } or nil end,
    GetItemStats = function() return nil end,
    GetItemInfo = function() return nil end,
    SetSlotItems = function() slotCalls = slotCalls + 1 end,
    CreateCharacterFrame = function() return { frame = fakeFrame, lists = lists, contextBar = { Refresh = function() end } } end,
  },
}
dofile(base .. "UI/CharacterView.lua")
View = BracketCore.View
assert_eq(View.IsAvailable(), true, "view available with the UI library")
assert_eq(hostName, "bracket-core-character", "registered as a planner host")
assert_eq(hostPriority, 10, "host priority above the Options page")
assert_eq(SlashCmdList["BRACKET14VIEW"], nil, "the view adds no slash command of its own")
assert_eq((View.Open()), true, "open succeeds")
assert_eq(frameShown, true, "window shown")
assert_eq(slotCalls >= 1, true, "slots filled on open")
assert_eq(lists.stats.rows > 0, true, "stats list filled")
assert_eq(lists.plan.sections, 3, "plan list has three sections")
assert_eq(progressSegment, "19", "the view shows the bracket chosen in the context")
View.Open()
assert_eq(frameShown, false, "second open toggles the window closed")

BracketCore.Config.CHARACTER_VIEW_ENABLED = false
assert_eq(View.IsAvailable(), false, "CHARACTER_VIEW_ENABLED = false disables the view")
BracketCore.Config.CHARACTER_VIEW_ENABLED = true
BracketCore.Config.UI_ENABLED = false
assert_eq(View.IsAvailable(), false, "UI_ENABLED = false disables the view")

if failures > 0 then
  print(string.format("%d test(s) failed", failures))
  os.exit(1)
end
print("All tests passed")
