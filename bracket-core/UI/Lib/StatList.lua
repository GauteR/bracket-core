-- Scrollable list of section headers and label/value rows, in the character-screen style.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

local Theme = UI.Theme
local ROW_HEIGHT, HEADER_HEIGHT = 20, 26

--- Create a stat list filling `parent` (anchored with the given insets). Returns the list with
--- :Clear(), :Section(title), :Row(label, value, r, g, b, icon) and :Finish() (sizes the scroll child).
function UI.CreateStatList(parent, left, top, right, bottom)
  local scroll = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", left or 0, top or 0)
  scroll:SetPoint("BOTTOMRIGHT", right or 0, bottom or 0)
  local content = CreateFrame("Frame", nil, scroll)
  content:SetSize(1, 1)
  scroll:SetScrollChild(content)

  local list = { scroll = scroll, content = content, rows = {}, used = 0, y = 0 }

  local function width()
    return math.max(scroll:GetWidth() or 0, 200) - 4
  end

  local function nextRow(self, height)
    self.used = self.used + 1
    local row = self.rows[self.used]
    if not row then
      row = CreateFrame("Frame", nil, content)
      row.bg = row:CreateTexture(nil, "BACKGROUND")
      row.bg:SetAllPoints()
      row.label = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
      row.icon = row:CreateTexture(nil, "ARTWORK")
      row.icon:SetSize(16, 16)
      row.icon:SetPoint("LEFT", 6, 0)
      row.value = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
      row.value:SetPoint("RIGHT", -8, 0)
      row.value:SetJustifyH("RIGHT")
      self.rows[self.used] = row
    end
    row:SetSize(width(), height)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -self.y)
    row:Show()
    self.y = self.y + height + 2
    return row
  end

  function list:Clear()
    for i = 1, self.used do
      self.rows[i]:Hide()
    end
    self.used, self.y = 0, 0
  end

  function list:Section(title)
    local row = nextRow(self, HEADER_HEIGHT)
    row.bg:SetColorTexture(0.25, 0.2, 0.1, 0.6)
    row.label:SetFontObject("GameFontNormalLarge")
    row.label:ClearAllPoints()
    row.label:SetPoint("CENTER")
    row.label:SetText(title)
    row.icon:Hide()
    row.value:SetText("")
  end

  function list:Row(label, value, r, g, b, icon)
    local row = nextRow(self, ROW_HEIGHT)
    row.bg:SetColorTexture(unpack(Theme.ROW_BG))
    row.label:SetFontObject("GameFontNormal")
    row.label:ClearAllPoints()
    row.label:SetPoint("LEFT", icon and 28 or 8, 0)
    if icon then
      row.icon:SetTexture(icon)
      row.icon:Show()
    else
      row.icon:Hide()
    end
    row.label:SetText(label)
    row.value:SetText(value)
    row.value:SetTextColor(r or 1, g or 1, b or 1)
  end

  function list:Finish()
    content:SetSize(width(), math.max(self.y, 1))
  end
  return list
end
