-- Equipment slot layout for the character-screen style view. Pure data; numbers are the classic
-- inventory slot ids (what GetInventoryItemID and Model item.slot use), so no INVSLOT_* globals needed.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

local Slots = {}
UI.Slots = Slots

--- id -> locale key of the slot name.
Slots.NAMES = {
  [1] = "SLOT_HEAD", [2] = "SLOT_NECK", [3] = "SLOT_SHOULDER", [4] = "SLOT_SHIRT", [5] = "SLOT_CHEST",
  [6] = "SLOT_WAIST", [7] = "SLOT_LEGS", [8] = "SLOT_FEET", [9] = "SLOT_WRIST", [10] = "SLOT_HANDS",
  [11] = "SLOT_FINGER1", [12] = "SLOT_FINGER2", [13] = "SLOT_TRINKET1", [14] = "SLOT_TRINKET2",
  [15] = "SLOT_BACK", [16] = "SLOT_MAINHAND", [17] = "SLOT_OFFHAND", [18] = "SLOT_RANGED", [19] = "SLOT_TABARD",
}

--- Display order, like the character screen: left column, right column, bottom row.
Slots.LAYOUT = {
  left = { 1, 2, 3, 15, 5, 4, 19, 9 },
  right = { 10, 6, 7, 8, 11, 12, 13, 14 },
  bottom = { 16, 17, 18 },
}

--- True when slotId is a known inventory slot. Pure.
function Slots.IsValid(slotId)
  return Slots.NAMES[slotId] ~= nil
end

--- First planned item per slot: { [slotId] = item }. Items without a valid slot are skipped. Pure.
function Slots.Index(items)
  local bySlot = {}
  for _, item in ipairs(items or {}) do
    if Slots.IsValid(item.slot) and bySlot[item.slot] == nil then
      bySlot[item.slot] = item
    end
  end
  return bySlot
end
