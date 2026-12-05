-- Header bar for the planning context: faction crest (locked to the logged-in character) and
-- dropdowns for bracket, race and class. Shares BracketCore.Context with the Options page.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

local Bar = {}
UI.ContextBar = Bar

Bar.HEIGHT = 36
-- Unverified in Forever: PvP faction badges used on the target frame / honor currency.
Bar.CRESTS = {
  Alliance = "Interface\\PVPFrame\\PVP-Currency-Alliance",
  Horde = "Interface\\PVPFrame\\PVP-Currency-Horde",
}

--- Display text for a context value; nil means Auto. kind: "class", "race" or "bracket". Pure given Core:T.
function Bar.FormatValue(kind, value)
  if kind == "bracket" then
    for _, segment in ipairs(Core:GetSegments()) do
      if segment.id == value then
        return Core:T("BAR_BRACKET", Core:T("WINDOW_BRACKET_FMT", segment.minLevel, segment.maxLevel))
      end
    end
    return Core:T("BAR_BRACKET", Core:T("BAR_AUTO"))
  end
  local name = value == nil and Core:T("BAR_AUTO") or Core:T((kind == "class" and "CLASS_" or "RACE_") .. value)
  return Core:T(kind == "class" and "BAR_CLASS" or "BAR_RACE", name)
end

--- Dropdown entries for a field: { key, text, selected, disabled }, concrete values only (no Auto entry:
--- the defaults are picked once from the logged-in character, see Context.Defaults). All classes are
--- listed; the ones the chosen race cannot play are disabled (the current class never is). Pure given Context.
function Bar.Entries(kind, current)
  local field = kind == "bracket" and "segmentId" or kind
  local entries = {}
  local context = Core.Context.Get()
  local values = Core.Context.Options(field)
  if kind == "class" then
    values = Core.Traits.CLASSES
  end
  for _, value in ipairs(values) do
    local text
    if kind == "bracket" then
      for _, segment in ipairs(Core:GetSegments()) do
        if segment.id == value then
          text = Core:T("WINDOW_BRACKET_FMT", segment.minLevel, segment.maxLevel)
        end
      end
    else
      text = Core:T((kind == "class" and "CLASS_" or "RACE_") .. value)
    end
    local disabled = false
    if kind == "class" and value ~= current then
      disabled = not Core.Traits.ClassAllowed(context.race, value, Core.GameAPI:GetFaction())
    end
    entries[#entries + 1] = { key = value, text = text or value, selected = value == current, disabled = disabled }
  end
  return entries
end

--- Apply a choice from a dropdown. Returns the result of Context.Set.
function Bar.Choose(kind, key)
  local field = kind == "bracket" and "segmentId" or kind
  local ok, err = Core.Context.Choose(field, key)
  if not ok and err then
    Core:Print(err)
  end
  return ok, err
end

local bars = {}

local function refresh(bar)
  local context = Core.Context.Get()
  bar.bracket:SetText(Bar.FormatValue("bracket", context.segmentId))
  bar.race:SetText(Bar.FormatValue("race", context.race))
  bar.class:SetText(Bar.FormatValue("class", context.class))
  local faction = Core.GameAPI:GetFaction()
  local crest = faction and Bar.CRESTS[faction]
  if crest then
    bar.crest:SetTexture(crest)
    bar.crest:Show()
  else
    bar.crest:Hide()
  end
  bar.faction = faction
end

--- Create the bar in parent at the top (TOPLEFT x, y). Returns the bar frame with :Refresh().
function Bar.Create(parent, x, y)
  local bar = CreateFrame("Frame", nil, parent)
  bar:SetSize(10, Bar.HEIGHT)
  bar:SetPoint("TOPLEFT", parent, "TOPLEFT", x or 0, y or 0)

  -- Crest: a plain badge, not clickable; the tooltip explains why it cannot be changed.
  local crestFrame = CreateFrame("Frame", nil, bar)
  crestFrame:SetSize(30, 30)
  crestFrame:SetPoint("LEFT", 0, 0)
  crestFrame:EnableMouse(true)
  bar.crest = crestFrame:CreateTexture(nil, "ARTWORK")
  bar.crest:SetAllPoints()
  crestFrame:SetScript("OnEnter", function(self)
    if GameTooltip then
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
      GameTooltip:SetText(tostring(bar.faction or "?"), 1, 1, 1)
      GameTooltip:Show()
    end
  end)
  crestFrame:SetScript("OnLeave", function()
    if GameTooltip then
      GameTooltip:Hide()
    end
  end)

  local specs = {
    { key = "bracket", width = 170, tip = "BAR_TIP_BRACKET" },
    { key = "race", width = 160, tip = "BAR_TIP_RACE" },
    { key = "class", width = 150, tip = "BAR_TIP_CLASS" },
  }
  local previous = crestFrame
  for _, spec in ipairs(specs) do
    local dd = UI.CreateDropdown(bar, spec.width)
    dd:SetPoint("LEFT", previous, "RIGHT", 8, 0)
    dd:SetTooltip(Core:T(spec.tip))
    dd.getOptions = function()
      return Bar.Entries(spec.key, Core.Context.Get()[spec.key == "bracket" and "segmentId" or spec.key])
    end
    dd.onSelect = function(choice) Bar.Choose(spec.key, choice) end
    bar[spec.key] = dd
    previous = dd
  end

  bar.Refresh = refresh
  bars[#bars + 1] = bar
  refresh(bar)
  return bar
end

local function refreshAll()
  for _, bar in ipairs(bars) do
    if bar:IsVisible() then
      refresh(bar)
    end
  end
end
Core:RegisterCallback("CONTEXT_CHANGED", refreshAll)
Core:RegisterCallback("STATE_CHANGED", refreshAll)
