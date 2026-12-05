-- Flat, modern window: dark fill with a thin border, a title bar and a plain close button.
-- Movable, and closable with Escape.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

local Theme = UI.Theme
UI.TITLE_HEIGHT = 26

local function closeButton(frame)
  local button = CreateFrame("Button", nil, frame)
  button:SetSize(UI.TITLE_HEIGHT, UI.TITLE_HEIGHT)
  button:SetPoint("TOPRIGHT", 0, 0)
  button.hover = button:CreateTexture(nil, "BACKGROUND")
  button.hover:SetAllPoints()
  button.hover:SetColorTexture(0.75, 0.2, 0.2, 0)
  local label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  label:SetPoint("CENTER", 0, 1)
  label:SetText("x")
  button:SetScript("OnEnter", function(self) self.hover:SetColorTexture(0.75, 0.2, 0.2, 0.9) end)
  button:SetScript("OnLeave", function(self) self.hover:SetColorTexture(0.75, 0.2, 0.2, 0) end)
  button:SetScript("OnClick", function() frame:Hide() end)
  return button
end

--- Create a window. opts: name (global frame name, required for Escape), title, width, height.
--- Returns a hidden frame with :SetWindowTitle(text). Content starts UI.TITLE_HEIGHT below the top.
function UI.CreateWindow(opts)
  local frame = UI.CreatePanel(UIParent, opts.name)
  frame:SetSize(opts.width or 640, opts.height or 460)
  frame:SetPoint("CENTER")
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  frame:SetFrameStrata("HIGH")
  frame:Hide()

  local bar = frame:CreateTexture(nil, "ARTWORK")
  bar:SetPoint("TOPLEFT", 1, -1)
  bar:SetPoint("TOPRIGHT", -1, -1)
  bar:SetHeight(UI.TITLE_HEIGHT - 1)
  bar:SetColorTexture(unpack(Theme.TITLE_BG))

  local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("LEFT", frame, "TOPLEFT", 12, -UI.TITLE_HEIGHT / 2)
  title:SetText(opts.title or "")
  function frame:SetWindowTitle(text)
    title:SetText(text or "")
  end

  frame.closeButton = closeButton(frame)

  if opts.name and UISpecialFrames then
    table.insert(UISpecialFrames, opts.name)
  end
  return frame
end
