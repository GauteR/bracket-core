-- Flat dropdown: a button showing the current value that opens a list below it. Not based on
-- Blizzard's UIDropDownMenu (old look, taint-prone). Clicking outside the list closes it.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

local Theme = UI.Theme
local ITEM_HEIGHT = 22

--- Total height of a list with `count` items. Pure.
function UI.DropDownListHeight(count)
  return count * ITEM_HEIGHT + 4
end

local function styledButton(parent)
  local ok, button = pcall(CreateFrame, "Button", nil, parent, "BackdropTemplate")
  if not ok or not button then
    button = CreateFrame("Button", nil, parent)
  end
  UI.ApplyPanelStyle(button)
  return button
end

--- Create a dropdown of the given width in parent. Set `dd.getOptions` to a function returning
--- a list of { key, text, selected, disabled } (called each time the list opens; a disabled entry is greyed out and cannot be picked) and `dd.onSelect(key)`.
--- :SetText(text) sets the shown value, :SetTooltip(title, body) the hover text.
function UI.CreateDropdown(parent, width)
  local dd = styledButton(parent)
  dd:SetSize(width, 24)

  dd.text = dd:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  dd.text:SetPoint("LEFT", 8, 0)
  dd.text:SetPoint("RIGHT", -18, 0)
  dd.text:SetJustifyH("LEFT")
  dd.arrow = dd:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  dd.arrow:SetPoint("RIGHT", -7, 0)
  dd.arrow:SetText("v")

  local catcher = CreateFrame("Button", nil, UIParent)
  catcher:SetAllPoints(UIParent)
  catcher:SetFrameStrata("FULLSCREEN_DIALOG")
  catcher:Hide()
  local popup = UI.CreatePanel(UIParent)
  popup:SetFrameStrata("FULLSCREEN_DIALOG")
  popup:SetFrameLevel(catcher:GetFrameLevel() + 5)
  popup:Hide()
  local rows = {}

  local function close()
    popup:Hide()
    catcher:Hide()
  end
  catcher:SetScript("OnClick", close)
  dd:SetScript("OnHide", close)

  local function row(index)
    local r = rows[index]
    if not r then
      r = CreateFrame("Button", nil, popup)
      r:SetHeight(ITEM_HEIGHT)
      r.hover = r:CreateTexture(nil, "BACKGROUND")
      r.hover:SetAllPoints()
      r.hover:SetColorTexture(1, 1, 1, 0)
      r.label = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      r.label:SetPoint("LEFT", 8, 0)
      r.label:SetPoint("RIGHT", -8, 0)
      r.label:SetJustifyH("LEFT")
      r:SetScript("OnEnter", function(self)
        if not self.disabled then
          self.hover:SetColorTexture(1, 1, 1, 0.12)
        end
      end)
      r:SetScript("OnLeave", function(self) self.hover:SetColorTexture(1, 1, 1, 0) end)
      rows[index] = r
    end
    return r
  end

  local function open()
    local options = dd.getOptions and dd.getOptions() or {}
    popup:ClearAllPoints()
    popup:SetPoint("TOPLEFT", dd, "BOTTOMLEFT", 0, -2)
    popup:SetSize(width, UI.DropDownListHeight(#options))
    for index, option in ipairs(options) do
      local r = row(index)
      r:ClearAllPoints()
      r:SetPoint("TOPLEFT", popup, "TOPLEFT", 2, -2 - (index - 1) * ITEM_HEIGHT)
      r:SetPoint("TOPRIGHT", popup, "TOPRIGHT", -2, -2 - (index - 1) * ITEM_HEIGHT)
      r.label:SetText(option.text)
      r.disabled = option.disabled == true
      if r.disabled then
        r.label:SetTextColor(unpack(Theme.DISABLED))
      elseif option.selected then
        r.label:SetTextColor(unpack(Theme.GOLD))
      else
        r.label:SetTextColor(1, 1, 1)
      end
      r.hover:SetColorTexture(1, 1, 1, 0)
      r:SetScript("OnClick", function()
        if r.disabled then
          return
        end
        close()
        if dd.onSelect then
          dd.onSelect(option.key)
        end
      end)
      r:Show()
    end
    for index = #options + 1, #rows do
      rows[index]:Hide()
    end
    catcher:Show()
    popup:Show()
  end

  dd:SetScript("OnClick", function()
    if popup:IsShown() then
      close()
    else
      open()
    end
  end)

  function dd:SetText(text)
    self.text:SetText(text or "")
  end

  function dd:SetTooltip(title, body)
    self:SetScript("OnEnter", function(self_)
      if GameTooltip then
        GameTooltip:SetOwner(self_, "ANCHOR_BOTTOM")
        GameTooltip:SetText(title, 1, 1, 1)
        if body then
          GameTooltip:AddLine(body, 1, 0.82, 0, true)
        end
        GameTooltip:Show()
      end
    end)
    self:SetScript("OnLeave", function()
      if GameTooltip then
        GameTooltip:Hide()
      end
    end)
  end

  return dd
end
