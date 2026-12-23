-- Character-screen view of the selected bracket, built with the core UI library.
-- Left: planned gear in the equipment slots around the player model (border = item quality).
-- Right: tab "Planned stats" (summed from the planned gear) and tab "Planner" (gear, to-do, shopping).
BracketCore = BracketCore or {}

local Addon = BracketCore
local View = {}
Addon.View = View

local FRAME_NAME = "BracketCoreCharacterFrame"
local TAB_ICONS = {
  stats = "Interface\\Icons\\INV_Chest_Cloth_17",
  plan = "Interface\\Icons\\INV_Misc_Note_01",
}

--- True when bracket-core provides what the view needs and the flag is on.
function View.IsAvailable()
  local core = BracketCore
  return type(core) == "table"
    and type(core.UI) == "table"
    and type(core.UI.CreateCharacterFrame) == "function"
    and type(core.Planner) == "table"
    and Addon.Config.ENABLED ~= false
    and Addon.Config.UI_ENABLED ~= false
    and Addon.Config.CHARACTER_VIEW_ENABLED ~= false
end

--- Slot entries for the character frame from planner gear progress. Only items (not quests or
--- custom entries) with a valid slot; the first planned item per slot wins. Pure.
--- progressList: { { item = {...}, done = bool }, ... } -> { [slotId] = { itemId, have } }
function View.SlotEntries(progressList, isValidSlot)
  local entries = {}
  for _, entry in ipairs(progressList or {}) do
    local item = entry.item
    if item and item.kind == "item" and isValidSlot(item.slot) and entries[item.slot] == nil then
      entries[item.slot] = { itemId = item.ref, have = entry.done == true }
    end
  end
  return entries
end

--- Ids of all planned items shown in slots. Pure.
function View.PlannedItemIds(entries)
  local ids = {}
  for _, entry in pairs(entries) do
    ids[#ids + 1] = entry.itemId
  end
  table.sort(ids)
  return ids
end

--- Display name for a plan entry: the note, else the client item name, else the id. Pure given getInfo.
function View.EntryLabel(item, getInfo)
  if item.note and item.note ~= "" then
    return item.note
  end
  if item.kind == "item" then
    local info = getInfo(item.ref)
    return (info and info.name) or ("item " .. tostring(item.ref))
  end
  if item.kind == "quest" then
    return "quest " .. tostring(item.ref)
  end
  return item.id
end

local MAIN_HAND_SLOT, RANGED_SLOT = 16, 18

--- Damage ranges of the planned main hand and ranged weapon: { mainHand = {low, high}, ranged = {...} }.
--- getDamage(itemId) returns { low, high } or nil. Pure given getDamage.
function View.WeaponRanges(entries, getDamage)
  local main, ranged = entries[MAIN_HAND_SLOT], entries[RANGED_SLOT]
  return {
    mainHand = main and getDamage(main.itemId) or nil,
    ranged = ranged and getDamage(ranged.itemId) or nil,
  }
end

local function fillStats(core, list, entries)
  list:Clear()
  local UI = core.UI
  local ids = View.PlannedItemIds(entries)
  local equipped = 0
  for _, entry in pairs(entries) do
    if entry.have then
      equipped = equipped + 1
    end
  end
  list:Section(Addon:T("SECTION_GENERAL"))
  list:Row(Addon:T("ROW_PLANNED"), tostring(#ids))
  list:Row(Addon:T("ROW_EQUIPPED"), string.format("%d/%d", equipped, #ids))

  local totals, _, unknown = UI.Stats.Sum(ids, UI.GetItemStats)
  local ranges = View.WeaponRanges(entries, UI.GetWeaponDamage)
  for _, section in ipairs(UI.Stats.Describe(totals, ranges)) do
    list:Section(section.title)
    for _, row in ipairs(section.rows) do
      list:Row(row.label, row.value, row.r, row.g, row.b, row.icon)
    end
  end
  if unknown > 0 then
    list:Row(Addon:T("ROW_STATS_UNKNOWN"), tostring(unknown), 1, 0.82, 0)
  end
  list:Finish()
end

local function fillPlan(core, list, progress)
  list:Clear()
  local UI = core.UI
  local sections = { { "gear", "SECTION_GEAR" }, { "todo", "SECTION_TODO" }, { "shopping", "SECTION_SHOPPING" } }
  for _, spec in ipairs(sections) do
    list:Section(Addon:T(spec[2]))
    local entries = progress and progress[spec[1]] or {}
    if #entries == 0 then
      list:Row(Addon:T("ROW_EMPTY"), "", 0.6, 0.6, 0.6)
    end
    for _, entry in ipairs(entries) do
      local label = View.EntryLabel(entry.item, UI.GetItemInfo)
      local value = entry.need > 1 and string.format("%d/%d", entry.have, entry.need) or (entry.done and "[x]" or "[ ]")
      list:Row(label, value, entry.done and 0.12 or 1, entry.done and 1 or 1, entry.done and 0 or 1)
    end
  end
  list:Finish()
end

local frameView

-- The bracket shown is the one chosen in the context bar.
local function shownSegmentId(core)
  local segment = core.Context and core.Context.GetSegment and core.Context.GetSegment()
  return segment and segment.id
end

--- Rebuild slots and lists from the current planner state.
function View.Refresh()
  if not frameView or not View.IsAvailable() then
    return
  end
  local core = BracketCore
  frameView.contextBar:Refresh()
  local segmentId = shownSegmentId(core)
  local progress = core.Planner.GetProgress(segmentId)
  local entries = View.SlotEntries(progress and progress.gear, core.UI.Slots.IsValid)
  core.UI.SetSlotItems(frameView, entries)
  fillStats(core, frameView.lists.stats, entries)
  fillPlan(core, frameView.lists.plan, progress)
end

local function build()
  local core = BracketCore
  frameView = core.UI.CreateCharacterFrame({
    name = FRAME_NAME,
    title = Addon:T("VIEW_TITLE"),
    tabs = {
      { key = "stats", icon = TAB_ICONS.stats, label = Addon:T("TAB_STATS") },
      { key = "plan", icon = TAB_ICONS.plan, label = Addon:T("TAB_PLAN") },
    },
  })
  frameView.frame:SetScript("OnShow", View.Refresh)
  return frameView
end

--- Open (or toggle) the window. Returns true, or false plus a locale key of core.
function View.Open()
  if not View.IsAvailable() then
    return false, "UI_DISABLED"
  end
  local created = frameView == nil
  if created then
    build()
  end
  local frame = frameView.frame
  if frame:IsShown() and not created then
    frame:Hide()
  else
    frame:Show()
    View.Refresh()
  end
  return true
end

--- Wire the view into core: /bracket window (and the minimap button) opens it, state changes and item data refresh it.
function View.Install()
  if not View.IsAvailable() then
    return false
  end
  local core = BracketCore
  if core.Window and core.Window.RegisterHost then
    core.Window.RegisterHost("bracket-core-character", View.Open, 10)
  end
  local function refreshIfShown()
    if frameView and frameView.frame:IsShown() then
      View.Refresh()
    end
  end
  core:RegisterCallback("STATE_CHANGED", refreshIfShown)
  core:RegisterCallback("CONTEXT_CHANGED", refreshIfShown)
  if type(CreateFrame) == "function" then
    -- Item names, icons and stats arrive from the server after the first request.
    local events = CreateFrame("Frame")
    events:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    events:SetScript("OnEvent", refreshIfShown)
  end
  return true
end

View.Install()
