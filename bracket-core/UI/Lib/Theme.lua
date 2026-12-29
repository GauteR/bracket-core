-- Shared UI library for the core views: theme, item info and small pure helpers.
-- Modules compose windows from BracketCore.UI; core itself only owns the widgets, not the content.
-- UI text is ASCII only: the Forever fonts show empty boxes for Unicode arrows and dashes.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

local Theme = {}
UI.Theme = Theme

-- Item quality as a Blazon border class (the colours are Blazon's WoW palette, item-*).
Theme.QUALITY_CLASSES = {
  [0] = "border-item-poor",
  [1] = "border-item-common",
  [2] = "border-item-uncommon",
  [3] = "border-item-rare",
  [4] = "border-item-epic",
  [5] = "border-item-legendary",
}
Theme.EMPTY_BORDER = "border-bracket-empty"
Theme.MISSING_ALPHA = 0.45
-- Text colours for FontStrings (r, g, b).
Theme.GOLD = { 1.00, 0.82, 0.00 }
Theme.DISABLED = { 0.45, 0.45, 0.45 }

-- The window look as Blazon classes. The colours are added to Blazon's theme (bg-bracket-panel, ...).
if not Blazon or not Blazon.Theme then
  error("bracket-core requires the blazon addon (## Dependencies: blazon)", 0)
end
local function hex(c)
  return string.format("#%02x%02x%02x", math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5))
end
Blazon.Theme.Extend({
  colors = {
    bracket = {
      panel = "rgba(18,18,23,0.96)",
      border = "#383845",
      row = "rgba(255,255,255,0.04)",
      section = "rgba(64,51,26,0.6)",
      empty = "#404040",
      gold = hex(Theme.GOLD),
      disabled = hex(Theme.DISABLED),
    },
  },
})
Theme.PANEL = "bg-bracket-panel border border-bracket-border"

--- Border class for an item quality; unknown or nil quality gives the empty-slot border. Pure.
function Theme.QualityClass(quality)
  return Theme.QUALITY_CLASSES[quality] or Theme.EMPTY_BORDER
end

--- Item info for an item id, or nil while the client has not cached it yet.
--- Returns { id, name, quality, icon, equipLoc }. Every client call is pcall-guarded.
function UI.GetItemInfo(itemId)
  local fn = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  if type(fn) ~= "function" or type(itemId) ~= "number" then
    return nil
  end
  local ok, name, _, quality, _, _, _, _, _, equipLoc, icon = pcall(fn, itemId)
  if not ok or not name then
    return nil
  end
  return { id = itemId, name = name, quality = quality, icon = icon, equipLoc = equipLoc }
end

--- Stat table (client key -> number) for an item id, or nil. Uses GetItemStats on an item string.
function UI.GetItemStats(itemId)
  if type(GetItemStats) ~= "function" or type(itemId) ~= "number" then
    return nil
  end
  local ok, stats = pcall(GetItemStats, "item:" .. itemId)
  if ok and type(stats) == "table" then
    return stats
  end
  return nil
end

local scanner

--- Damage range { low, high } of a weapon, read from its tooltip ("16 - 25 Damage"), or nil while the
--- item is not cached or has no damage line. Needs UI.Stats (loaded after this file; used at run time).
function UI.GetWeaponDamage(itemId)
  if type(itemId) ~= "number" or type(CreateFrame) ~= "function" or not UIParent then
    return nil
  end
  if not scanner then
    local ok, tip = pcall(CreateFrame, "GameTooltip", "BracketCoreScanTooltip", nil, "GameTooltipTemplate")
    if not ok or not tip then
      return nil
    end
    scanner = tip
  end
  scanner:SetOwner(UIParent, "ANCHOR_NONE")
  if not pcall(scanner.SetItemByID, scanner, itemId) then
    return nil
  end
  local lines = scanner:NumLines()
  if type(lines) ~= "number" then
    return nil
  end
  for line = 1, lines do
    local fontString = _G["BracketCoreScanTooltipTextLeft" .. line]
    local low, high = UI.Stats.ParseDamageRange(fontString and fontString:GetText())
    if low then
      return { low, high }
    end
  end
  return nil
end

--- Flat panel (dark fill, 1 px border) as a Blazon Box. `classes` adds to the panel look.
function UI.CreatePanel(parent, name, classes)
  return Blazon.Box(parent, Theme.PANEL .. (classes and (" " .. classes) or ""), { name = name })
end
