-- Scrollable list of section headers and label/value rows, in the character-screen style.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

local ROW_HEIGHT, HEADER_HEIGHT = 20, 26

--- Create a stat list in `parent`, inset from its edges by left, top, right and bottom pixels (all
--- positive). It scrolls with the mouse wheel. Returns the list with :Clear(), :Section(title),
--- :Row(label, value, r, g, b, icon) and :Finish() (sets the scroll height).
function UI.CreateStatList(parent, left, top, right, bottom)
  local scroll = Blazon.Scroll(parent, string.format("absolute left-[%dpx] top-[%dpx] right-[%dpx] bottom-[%dpx]",
    left or 0, top or 0, right or 0, bottom or 0))
  local content = scroll.content

  local list = { scroll = scroll, content = content, rows = {}, used = 0, y = 0 }

  local function nextRow(self, height, background)
    self.used = self.used + 1
    local row = self.rows[self.used]
    if not row then
      row = Blazon.Box(content, "")
      row.icon = Blazon.Icon(row, "absolute left-[6px] top-[2px] w-[16px] h-[16px]")
      row.label = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
      row.value = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
      row.value:SetPoint("RIGHT", -8, 0)
      row.value:SetJustifyH("RIGHT")
      self.rows[self.used] = row
    end
    row:SetClasses(string.format("absolute left-0 right-0 top-[%dpx] h-[%dpx] %s", self.y, height, background))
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
    local row = nextRow(self, HEADER_HEIGHT, "bg-bracket-section")
    row.label:SetFontObject("GameFontNormalLarge")
    row.label:ClearAllPoints()
    row.label:SetPoint("CENTER")
    row.label:SetText(title)
    row.icon:Hide()
    row.value:SetText("")
  end

  function list:Row(label, value, r, g, b, icon)
    local row = nextRow(self, ROW_HEIGHT, "bg-bracket-row")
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
    scroll:SetContentHeight(self.y)
  end
  return list
end
