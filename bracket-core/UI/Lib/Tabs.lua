-- Icon tabs that switch between content panels. Selecting a tab shows its panel and hides the others.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

local Theme = UI.Theme

--- Create tabs in parent. specs: list of { key, icon (texture path), label (text), panel (frame) }.
--- Returns { Select(key), Selected() }. The first tab is selected initially.
function UI.CreateTabs(parent, specs, x, y, size)
  size = size or 32
  local tabs = { buttons = {}, selected = nil }

  function tabs:Select(key)
    self.selected = key
    for _, spec in ipairs(specs) do
      local active = spec.key == key
      if spec.panel then
        if active then spec.panel:Show() else spec.panel:Hide() end
      end
      local button = self.buttons[spec.key]
      button.icon:SetDesaturated(not active)
      if active then
        button.border:SetColorTexture(unpack(Theme.GOLD))
      else
        button.border:SetColorTexture(0.25, 0.25, 0.25, 1)
      end
    end
  end

  function tabs:Selected()
    return self.selected
  end

  for index, spec in ipairs(specs) do
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(size, size)
    button:SetPoint("TOPLEFT", parent, "TOPLEFT", x + (index - 1) * (size + 6), y)
    button.border = button:CreateTexture(nil, "BACKGROUND")
    button.border:SetAllPoints()
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetPoint("TOPLEFT", 2, -2)
    button.icon:SetPoint("BOTTOMRIGHT", -2, 2)
    button.icon:SetTexture(spec.icon)
    button:SetScript("OnClick", function() tabs:Select(spec.key) end)
    button:SetScript("OnEnter", function(self)
      if GameTooltip then
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(spec.label, 1, 1, 1)
        GameTooltip:Show()
      end
    end)
    button:SetScript("OnLeave", function()
      if GameTooltip then
        GameTooltip:Hide()
      end
    end)
    tabs.buttons[spec.key] = button
  end

  if specs[1] then
    tabs:Select(specs[1].key)
  end
  return tabs
end
