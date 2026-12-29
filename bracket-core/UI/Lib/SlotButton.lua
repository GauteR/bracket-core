-- Equipment slot button: item icon with a quality-coloured border, dimmed when the item is missing.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

local Theme = UI.Theme

local function showTooltip(button)
  if not GameTooltip then
    return
  end
  GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
  if button.itemId and GameTooltip.SetItemByID then
    GameTooltip:SetItemByID(button.itemId)
  else
    GameTooltip:SetText(Core:T(UI.Slots.NAMES[button.slotId] or "SLOT_UNKNOWN"), 1, 1, 1)
  end
  if button.itemId then
    GameTooltip:AddLine(Core:T(button.have and "SLOT_EQUIPPED" or "SLOT_NOT_EQUIPPED"), 1, 0.82, 0)
  end
  GameTooltip:Show()
end

--- Create a slot button for an inventory slot id. Returns the button with
--- :SetItem(itemId or nil, have) - have = true when equipped, false when only planned.
--- A Blazon button whose border colour is the item quality; the icon is a Blazon icon inside it.
function UI.CreateSlotButton(parent, slotId, size)
  size = size or 36
  local base = string.format("w-[%dpx] h-[%dpx] border-2", size, size)
  local button = Blazon.Button(parent, base .. " " .. Theme.QualityClass(nil))
  button.slotId = slotId

  button.icon = Blazon.Icon(button, "absolute left-[2px] top-[2px] right-[2px] bottom-[2px]")

  button:SetScript("OnEnter", showTooltip)
  button:SetScript("OnLeave", function()
    if GameTooltip then
      GameTooltip:Hide()
    end
  end)

  function button:SetItem(itemId, have)
    self.itemId, self.have = itemId, have
    if not itemId then
      self.icon:SetTexture(nil)
      self.icon:SetAlpha(1)
      self:SetClasses(base .. " " .. Theme.QualityClass(nil))
      return
    end
    local info = UI.GetItemInfo(itemId)
    -- Item not cached yet: show a placeholder icon and the empty border until the host refreshes.
    self.icon:SetTexture((info and info.icon) or "Interface\\Icons\\INV_Misc_QuestionMark")
    self.icon:SetAlpha(have and 1 or Theme.MISSING_ALPHA)
    self:SetClasses(base .. " " .. Theme.QualityClass(info and info.quality))
  end

  button:SetItem(nil)
  return button
end

--- A column (or row) of slot buttons. Returns { buttons = { [slotId] = button }, SetItems = fn }.
--- orientation: "vertical" or "horizontal"; x, y is the TOPLEFT offset of the first button.
function UI.CreateSlotColumn(parent, slotIds, orientation, x, y, size, gap)
  size, gap = size or 36, gap or 4
  local column = { buttons = {} }
  for index, slotId in ipairs(slotIds) do
    local button = UI.CreateSlotButton(parent, slotId, size)
    local offset = (index - 1) * (size + gap)
    if orientation == "horizontal" then
      button:SetPoint("TOPLEFT", parent, "TOPLEFT", x + offset, y)
    else
      button:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y - offset)
    end
    column.buttons[slotId] = button
  end

  --- entries: { [slotId] = { itemId = n, have = bool } }; slots without an entry are cleared.
  function column:SetItems(entries)
    for slotId, button in pairs(self.buttons) do
      local entry = entries and entries[slotId]
      button:SetItem(entry and entry.itemId, entry and entry.have)
    end
  end
  return column
end
