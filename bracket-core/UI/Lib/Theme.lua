-- Shared UI library for the bracket-NN modules: theme, item info and small pure helpers.
-- Modules compose windows from BracketCore.UI; core itself only owns the widgets, not the content.
-- UI text is ASCII only: the Forever fonts show empty boxes for Unicode arrows and dashes.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

local Theme = {}
UI.Theme = Theme

-- Item quality colours (Blizzard defaults); used when GetItemQualityColor is unavailable.
Theme.QUALITY_COLORS = {
  [0] = { 0.62, 0.62, 0.62 }, -- poor
  [1] = { 1.00, 1.00, 1.00 }, -- common
  [2] = { 0.12, 1.00, 0.00 }, -- uncommon
  [3] = { 0.00, 0.44, 0.87 }, -- rare
  [4] = { 0.64, 0.21, 0.93 }, -- epic
  [5] = { 1.00, 0.50, 0.00 }, -- legendary
}
Theme.EMPTY_BORDER = { 0.25, 0.25, 0.25 }
Theme.MISSING_ALPHA = 0.45
Theme.PANEL_BG = { 0.07, 0.07, 0.09, 0.96 }
Theme.TITLE_BG = { 0.11, 0.11, 0.14, 1 }
Theme.BORDER = { 0.22, 0.22, 0.27, 1 }
Theme.ROW_BG = { 1, 1, 1, 0.04 }
Theme.GOOD = { 0.12, 1.00, 0.00 }
Theme.GOLD = { 1.00, 0.82, 0.00 }
Theme.DISABLED = { 0.45, 0.45, 0.45 }

--- RGB for an item quality; unknown or nil quality gives the empty-slot border colour. Pure.
function Theme.QualityColor(quality)
  local color = Theme.QUALITY_COLORS[quality]
  if not color then
    color = Theme.EMPTY_BORDER
  end
  return color[1], color[2], color[3]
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

--- Flat panel style: dark fill with a 1 px border (BackdropTemplate when available, else a texture).
function UI.ApplyPanelStyle(frame)
  if frame.SetBackdrop then
    frame:SetBackdrop({
      bgFile = "Interface\\Buttons\\WHITE8X8",
      edgeFile = "Interface\\Buttons\\WHITE8X8",
      edgeSize = 1,
      insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    frame:SetBackdropColor(unpack(Theme.PANEL_BG))
    frame:SetBackdropBorderColor(unpack(Theme.BORDER))
  else
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(unpack(Theme.PANEL_BG))
  end
end

--- CreateFrame with BackdropTemplate when the client supports it, else a plain frame.
function UI.CreatePanel(parent, name)
  local ok, frame = pcall(CreateFrame, "Frame", name, parent, "BackdropTemplate")
  if not ok or not frame then
    frame = CreateFrame("Frame", name, parent)
  end
  UI.ApplyPanelStyle(frame)
  return frame
end
