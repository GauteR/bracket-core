-- Planner controls for the Options page, in the Blizzard Settings row style (same as fundraiser):
-- section headers, full-width rows with the label on the left and the control in a fixed right column.
-- Choose a bracket, class, faction and race to plan for; any character can plan any bracket.
-- The controls are a reusable component: Window.Create(parent, y) can be mounted in several hosts
-- (the Options page now, a main window later). All instances share Core.Context, so they stay in sync.
BracketCore = BracketCore or {}

local Core = BracketCore
local Window = {}
Core.Window = Window

Window.CONTENT_WIDTH = 560
local LABEL_WIDTH = 280
local CONTROL_X = 320 -- x of the right-hand control column

local FIELDS = {
  { field = "segmentId", label = "WINDOW_BRACKET", tip = "OPTIONS_TIP_BRACKET" },
  { field = "class", label = "WINDOW_CLASS", tip = "OPTIONS_TIP_CLASS" },
  { field = "faction", label = "WINDOW_FACTION", tip = "OPTIONS_TIP_FACTION" },
  { field = "race", label = "WINDOW_RACE", tip = "OPTIONS_TIP_RACE" },
}

--- Text shown for the current value of a field ("Auto" follows the logged-in character).
function Window.FormatValue(field, value)
  if value == nil then
    return Core:T("WINDOW_AUTO")
  end
  if field == "segmentId" then
    for _, segment in ipairs(Core:GetSegments()) do
      if segment.id == value then
        return Core:T("WINDOW_BRACKET_FMT", segment.minLevel, segment.maxLevel)
      end
    end
  end
  return tostring(value)
end

local function attachTooltip(frame, key)
  frame:EnableMouse(true)
  frame:SetScript("OnEnter", function(self)
    if not GameTooltip then
      return
    end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(Core:T(key .. "_TITLE"), 1, 1, 1)
    GameTooltip:AddLine(Core:T(key .. "_BODY"), 1, 0.82, 0, true)
    GameTooltip:Show()
  end)
  frame:SetScript("OnLeave", function()
    if GameTooltip then
      GameTooltip:Hide()
    end
  end)
end

local function addSectionHeader(parent, text, y)
  local fs = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  fs:SetPoint("TOPLEFT", 16, y)
  fs:SetText(text)
  return y - 22
end

local function newRow(parent, labelText, height, y)
  local row = CreateFrame("Frame", nil, parent)
  row:SetSize(Window.CONTENT_WIDTH - 32, height)
  row:SetPoint("TOPLEFT", 16, y)
  row.bg = row:CreateTexture(nil, "BACKGROUND")
  row.bg:SetAllPoints()
  row.bg:SetColorTexture(1, 1, 1, 0.04)

  local label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  label:SetPoint("LEFT", 8, 0)
  label:SetWidth(LABEL_WIDTH)
  label:SetJustifyH("LEFT")
  label:SetText(labelText)
  return row
end

local function cycle(field, step)
  local ok, err = Core.Context.Cycle(field, step)
  if not ok and err then
    Core:Print(err)
  end
end

local function addChoiceRow(parent, spec, y, readOnly)
  if readOnly then
    -- Shows the value only: nothing can be set here (the choices are made in the planner window).
    local row = newRow(parent, Core:T(spec.label), 22, y)
    local value = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    value:SetPoint("LEFT", CONTROL_X - 16, 0)
    value:SetWidth(220)
    value:SetJustifyH("LEFT")
    return { field = spec.field, value = value }, y - 24
  end
  local row = newRow(parent, Core:T(spec.label), 26, y)
  attachTooltip(row, spec.tip)

  local prev = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
  prev:SetSize(24, 20)
  prev:SetPoint("LEFT", CONTROL_X - 16, 0)
  prev:SetText("<")
  prev:SetScript("OnClick", function() cycle(spec.field, -1) end)

  local value = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  value:SetPoint("LEFT", prev, "RIGHT", 6, 0)
  value:SetWidth(150)
  value:SetJustifyH("CENTER")

  local nextButton = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
  nextButton:SetSize(24, 20)
  nextButton:SetPoint("LEFT", value, "RIGHT", 6, 0)
  nextButton:SetText(">")
  nextButton:SetScript("OnClick", function() cycle(spec.field, 1) end)

  return { field = spec.field, value = value }, y - 28
end

local function addStatusRow(parent, labelText, y)
  local row = newRow(parent, labelText, 22, y)
  local value = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  value:SetPoint("LEFT", CONTROL_X - 16, 0)
  value:SetWidth(220)
  value:SetJustifyH("LEFT")
  return value, y - 24
end

-- Every mounted instance; refreshed together when the context or the game state changes.
local instances = {}

local function refreshInstance(self)
  local context = Core.Context.Get()
  for _, row in ipairs(self.rows) do
    row.value:SetText(Window.FormatValue(row.field, context[row.field]))
  end

  if not self.summaryValues.progress then
    return
  end
  local summary = Core.Planner.GetSummary()
  if not summary then
    for _, value in pairs(self.summaryValues) do
      value:SetText("-")
    end
    self.note:SetText(Core:T("OPTIONS_NO_PLAN"))
    return
  end
  self.summaryValues.progress:SetText(Core:T("OPTIONS_PROGRESS_FMT", summary.done, summary.total, summary.percent))
  for _, listName in ipairs(Core.Model.LISTS) do
    self.summaryValues[listName]:SetText(Core:T("OPTIONS_LIST_FMT", summary[listName].done, summary[listName].total))
  end
  self.note:SetText(summary.preview and Core:T("OPTIONS_PREVIEW_NOTE") or "")
end

--- Refresh every mounted instance (all of them, or only the visible ones).
function Window:RefreshAll(onlyVisible)
  for _, instance in ipairs(instances) do
    if not onlyVisible or instance.parent:IsVisible() then
      instance:Refresh()
    end
  end
end

--- Mount a new set of planner controls in parent, starting at y (negative offset from the top).
--- opts.readOnly = true shows the chosen values (and the summary) without any controls.
--- opts.summary = false leaves out the progress summary section (default: shown).
--- Returns the instance (with `:Refresh()` and `.parent`) and the next free y. The host should call
--- instance:Refresh() when it is shown; hidden hosts are skipped by the automatic refresh.
function Window.Create(parent, y, opts)
  local readOnly = opts and opts.readOnly == true
  local showSummary = not (opts and opts.summary == false)
  local instance = { rows = {}, summaryValues = {}, parent = parent, Refresh = refreshInstance }

  y = addSectionHeader(parent, Core:T("OPTIONS_SECTION_PLAN"), y)
  local shown = 0
  for _, spec in ipairs(FIELDS) do
    -- The faction is always the logged-in character's, so there is nothing to choose.
    if not (spec.field == "faction" and Core.Config.LOCK_FACTION) then
      shown = shown + 1
      instance.rows[shown], y = addChoiceRow(parent, spec, y, readOnly)
    end
  end
  y = y - 4

  if readOnly then
    y = y - 12
  else
    local reset = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    reset:SetSize(160, 24)
    reset:SetPoint("TOPLEFT", 16, y)
    reset:SetText(Core:T("WINDOW_RESET"))
    reset:SetScript("OnClick", function() Core.Context.Reset() end)
    y = y - 40
  end

  if showSummary then
    y = addSectionHeader(parent, Core:T("OPTIONS_SECTION_SUMMARY"), y)
    instance.summaryValues.progress, y = addStatusRow(parent, Core:T("OPTIONS_ROW_PROGRESS"), y)
    instance.summaryValues.gear, y = addStatusRow(parent, Core:T("OPTIONS_ROW_GEAR"), y)
    instance.summaryValues.todo, y = addStatusRow(parent, Core:T("OPTIONS_ROW_TODO"), y)
    instance.summaryValues.shopping, y = addStatusRow(parent, Core:T("OPTIONS_ROW_SHOPPING"), y)

    instance.note = parent:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    instance.note:SetPoint("TOPLEFT", 24, y - 4)
    instance.note:SetWidth(Window.CONTENT_WIDTH - 48)
    instance.note:SetJustifyH("LEFT")
    instance.note:SetWordWrap(true)
    y = y - 40
  end

  instances[#instances + 1] = instance
  instance:Refresh()
  return instance, y
end

-- Hosts that can show the planner (Options page now, a main window later). Open() uses the
-- registered host with the highest priority; if it cannot open, the next one is tried.
local hosts = {}

--- Register a host: name (unique), open = function() -> ok, reasonKey, priority (higher wins).
function Window.RegisterHost(name, open, priority)
  for i, host in ipairs(hosts) do
    if host.name == name then
      table.remove(hosts, i)
      break
    end
  end
  hosts[#hosts + 1] = { name = name, open = open, priority = priority or 0 }
  table.sort(hosts, function(x, y) return x.priority > y.priority end)
end

--- Open the planner in the best available host. Returns true, or false plus a locale key.
function Window.Open()
  local reason = "UI_DISABLED"
  for _, host in ipairs(hosts) do
    local ok, why = host.open()
    if ok then
      return true
    end
    reason = why or reason
  end
  return false, reason
end

Core:RegisterCallback("CONTEXT_CHANGED", function() Window:RefreshAll(true) end)
Core:RegisterCallback("STATE_CHANGED", function() Window:RefreshAll(true) end)
