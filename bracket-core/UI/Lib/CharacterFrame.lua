-- Character-screen style layout: slot columns around a player model on the left, icon tabs and a
-- stat list on the right. Content-free: a bracket module fills the slots and the lists.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

local SLOT = 36
local GAP = 4
local LEFT_WIDTH = 330
local LIST_TOP = -52
-- The right panel (tabs and lists) is twice as wide as the original 290; the left part stays fixed.
local RIGHT_WIDTH = 580
local FRAME_WIDTH = 8 + LEFT_WIDTH + 4 + RIGHT_WIDTH + 8
-- Left part (model and slots) keeps its size; the window is 1.5x the original 460 high.
local LEFT_HEIGHT = 420
local FRAME_HEIGHT = 690 + UI.ContextBar.HEIGHT

--- Create the window and its parts. opts: name, title, width, height, tabs = list of
--- { key, icon, label }. Returns { frame, left, right, bottom, model, tabs, lists = { [key] = StatList } }.
function UI.CreateCharacterFrame(opts)
  local height = opts.height or FRAME_HEIGHT
  local frame = UI.CreateWindow({ name = opts.name, title = opts.title, width = opts.width or FRAME_WIDTH, height = height })
  local view = { frame = frame, lists = {} }

  -- The header band under the title bar has the title bar's colour, so both read as one header.
  local band = frame:CreateTexture(nil, "ARTWORK")
  band:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -UI.TITLE_HEIGHT)
  band:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -UI.TITLE_HEIGHT)
  band:SetHeight(UI.ContextBar.HEIGHT + 6)
  band:SetColorTexture(unpack(UI.Theme.TITLE_BG))

  -- Planning context (faction crest, bracket, race, class) under the title bar.
  view.contextBar = UI.ContextBar.Create(frame, 10, -(UI.TITLE_HEIGHT + 4))
  local top = UI.TITLE_HEIGHT + 6 + UI.ContextBar.HEIGHT

  local leftPanel = CreateFrame("Frame", nil, frame)
  leftPanel:SetPoint("TOPLEFT", 8, -top)
  leftPanel:SetSize(LEFT_WIDTH, LEFT_HEIGHT)
  local rightPanel = CreateFrame("Frame", nil, frame)
  rightPanel:SetPoint("TOPLEFT", LEFT_WIDTH + 12, -top)
  rightPanel:SetPoint("BOTTOMRIGHT", -8, 8)
  UI.ApplyPanelStyle(rightPanel)

  view.left = UI.CreateSlotColumn(leftPanel, UI.Slots.LAYOUT.left, "vertical", 8, -8, SLOT, GAP)
  view.right = UI.CreateSlotColumn(leftPanel, UI.Slots.LAYOUT.right, "vertical", LEFT_WIDTH - SLOT - 8, -8, SLOT, GAP)
  local bottomWidth = #UI.Slots.LAYOUT.bottom * (SLOT + GAP) - GAP
  view.bottom = UI.CreateSlotColumn(leftPanel, UI.Slots.LAYOUT.bottom, "horizontal",
    (LEFT_WIDTH - bottomWidth) / 2, -(8 + 8 * (SLOT + GAP)), SLOT, GAP)

  view.model = UI.CreateModelView(leftPanel)
  view.model:SetPoint("TOPLEFT", SLOT + 16, -8)
  view.model:SetPoint("BOTTOMRIGHT", leftPanel, "BOTTOMRIGHT", -(SLOT + 16), SLOT + 12)

  local specs = {}
  for _, tab in ipairs(opts.tabs or {}) do
    local panel = CreateFrame("Frame", nil, rightPanel)
    panel:SetAllPoints()
    view.lists[tab.key] = UI.CreateStatList(panel, 6, LIST_TOP, -26, 6)
    specs[#specs + 1] = { key = tab.key, icon = tab.icon, label = tab.label, panel = panel }
  end
  view.tabs = UI.CreateTabs(rightPanel, specs, 10, -8, 32)
  return view
end

--- Fill all three slot columns from { [slotId] = { itemId, have } }; slots without an entry are cleared.
function UI.SetSlotItems(view, entries)
  view.left:SetItems(entries)
  view.right:SetItems(entries)
  view.bottom:SetItems(entries)
end
