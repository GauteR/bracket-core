-- Options -> AddOns -> PvP Brackets Core (Settings canvas), same layout as fundraiser:
-- outer scroll, title + version, help blurb, then the planner values (read only, no summary), a reusable component from UI/Window.lua.
-- Core owns the only Options page; the bracket-NN modules have none.
BracketCore = BracketCore or {}

local Core = BracketCore
local Options = {}
Core.Options = Options

local function GetMeta(field, fallback)
  local value
  if C_AddOns and C_AddOns.GetAddOnMetadata then
    value = C_AddOns.GetAddOnMetadata(Core.Config.ADDON_NAME, field)
  elseif GetAddOnMetadata then
    value = GetAddOnMetadata(Core.Config.ADDON_NAME, field)
  end
  if value == nil or value == "" then
    return fallback
  end
  return value
end

-- TOC keeps ## Version: @project-version@ for the packager; show Config.VERSION until substituted.
function Options:GetDisplayVersion()
  local meta = GetMeta("Version", nil)
  if meta and not string.find(meta, "@", 1, true) then
    return meta
  end
  return Core.Config.VERSION or "?"
end

function Options:Initialize()
  if self.registered or not Core.Config.UI_ENABLED then
    return
  end
  if not Settings or not Settings.RegisterCanvasLayoutCategory or not CreateFrame then
    return
  end

  local panel = CreateFrame("Frame", "BracketCoreOptionsPanel")
  panel.name = GetMeta("Title", Core:T("WINDOW_TITLE"))
  panel:Hide()

  -- Required by the Settings canvas layout.
  function panel:OnCommit() end
  function panel:OnDefault() end
  function panel:OnRefresh()
    Core.Window:RefreshAll()
  end

  -- Outer Settings canvas; inner scroll matches Blizzard AddOns option pages.
  local scroll = CreateFrame("ScrollFrame", "BracketCoreOptionsScroll", panel, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 0, -8)
  scroll:SetPoint("BOTTOMRIGHT", -28, 8)

  local content = CreateFrame("Frame", "BracketCoreOptionsContent", scroll)
  content:SetSize(Core.Window.CONTENT_WIDTH, 600)
  scroll:SetScrollChild(content)
  panel.content = content

  local y = -12
  local title = content:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, y)
  title:SetText(panel.name)

  local version = content:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  version:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
  version:SetText(Core:T("OPTIONS_VERSION_FMT", self:GetDisplayVersion()))
  y = y - 40

  local help = content:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  help:SetPoint("TOPLEFT", 16, y)
  help:SetWidth(Core.Window.CONTENT_WIDTH - 40)
  help:SetJustifyH("LEFT")
  help:SetJustifyV("TOP")
  help:SetWordWrap(true)
  help:SetText(Core:T("OPTIONS_HELP"))
  y = y - 36

  self.controls, y = Core.Window.Create(content, y, { readOnly = true, summary = false })
  content:SetHeight(math.abs(y) + 24)
  panel:SetScript("OnShow", function()
    self.controls:Refresh()
  end)

  local ok, category = pcall(Settings.RegisterCanvasLayoutCategory, panel, panel.name)
  if not ok or not category then
    return
  end

  -- Keep the system ID intact: overwriting category.ID breaks OpenToCategory on Forever.
  local categoryID
  if category.GetID then
    local okId, id = pcall(category.GetID, category)
    if okId then
      categoryID = id
    end
  end
  if categoryID == nil then
    categoryID = category.ID
  end

  if not pcall(Settings.RegisterAddOnCategory, category) then
    return
  end

  self.panel = panel
  self.category = category
  self.categoryID = categoryID
  self.categoryName = panel.name
  self.registered = true
end

--- Values to hand to Settings.OpenToCategory, in the order fundraiser found to work on Forever:
--- panel name, category.ID, the numeric ID and finally the category object. Pure.
function Options.CollectOpenCandidates(categoryID, category, panelName)
  local candidates = {}
  local function add(value)
    if value == nil then
      return
    end
    for _, existing in ipairs(candidates) do
      if existing == value then
        return
      end
    end
    candidates[#candidates + 1] = value
  end
  add(panelName)
  if category then
    add(category.ID)
  end
  add(categoryID)
  add(category)
  return candidates
end

local function isOurs(current, category, categoryID, panelName)
  if current == nil then
    return true
  end
  if current == category then
    return true
  end
  local currentID
  if current.GetID then
    local ok, id = pcall(current.GetID, current)
    if ok then
      currentID = id
    end
  end
  currentID = currentID or current.ID
  for _, id in ipairs({ categoryID, category.ID, panelName }) do
    if id ~= nil and currentID ~= nil and tostring(id) == tostring(currentID) then
      return true
    end
  end
  return current.name == panelName or current.Name == panelName
end

--- Open the planner page in the Settings panel.
--- Returns true when the page was opened; otherwise false plus a locale key for the reason.
function Options:Open()
  if not self.registered then
    return false, "UI_DISABLED"
  end
  local category, categoryID, name = self.category, self.categoryID, self.categoryName

  local function shown()
    return SettingsPanel and SettingsPanel:IsShown()
  end
  local function onOurPage()
    if not shown() then
      return false
    end
    if not SettingsPanel.GetCurrentCategory then
      return true
    end
    return isOurs(SettingsPanel:GetCurrentCategory(), category, categoryID, name)
  end

  local softOk = false
  if Settings and Settings.OpenToCategory then
    for _, candidate in ipairs(Options.CollectOpenCandidates(categoryID, category, name)) do
      -- Some clients need two calls (same quirk as InterfaceOptionsFrame_OpenToCategory).
      local ok = pcall(Settings.OpenToCategory, candidate)
      pcall(Settings.OpenToCategory, candidate)
      if ok then
        if onOurPage() then
          return true
        end
        if shown() then
          softOk = true
        end
      end
    end
  end

  if InterfaceOptionsFrame_OpenToCategory and self.panel then
    pcall(InterfaceOptionsFrame_OpenToCategory, self.panel)
    pcall(InterfaceOptionsFrame_OpenToCategory, self.panel)
    if shown() then
      return true
    end
  end

  if softOk then
    return false, "UI_OPEN_MANUALLY"
  end
  if SettingsPanel and not shown() and ShowUIPanel and pcall(ShowUIPanel, SettingsPanel) then
    return false, "UI_OPEN_MANUALLY"
  end
  return false, "OPTIONS_OPEN_FAILED"
end

Core.Window.RegisterHost("options", function() return Options:Open() end, 0)

if CreateFrame then
  local eventFrame = CreateFrame("Frame")
  eventFrame:RegisterEvent("PLAYER_LOGIN")
  eventFrame:SetScript("OnEvent", function()
    Options:Initialize()
  end)
end
