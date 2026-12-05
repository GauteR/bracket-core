-- 3D model of the player like the character screen. No buttons: drag the model with the left mouse
-- button to turn it, and zoom with the mouse wheel.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

local ZOOM_STEP = 0.15
local MIN_ZOOM, MAX_ZOOM = 0, 1
local DRAG_SENSITIVITY = 0.01 -- radians per pixel of horizontal mouse movement
local ZOOM_IN_SCALE = 0.4 -- camera distance scale at full zoom (1 = default distance)

--- Clamp a camera zoom value. Pure.
function UI.ClampZoom(value)
  return math.max(MIN_ZOOM, math.min(MAX_ZOOM, value))
end

--- Facing while dragging: dragging left turns the character left, dragging right turns it right. Pure.
function UI.DragFacing(startFacing, startX, currentX)
  return startFacing + (currentX - startX) * DRAG_SENSITIVITY
end

--- Camera distance scale for a zoom value (0 = default distance, 1 = closest). Pure.
function UI.ZoomScale(zoom)
  return 1 - (1 - ZOOM_IN_SCALE) * UI.ClampZoom(zoom)
end

--- Create the model view in parent. Returns the container with :Refresh() (re-reads the player).
--- When the client has no PlayerModel the container is just an empty frame.
function UI.CreateModelView(parent)
  local container = CreateFrame("Frame", nil, parent)
  function container:Refresh() end

  local ok, model = pcall(CreateFrame, "PlayerModel", nil, container)
  if not ok or not model then
    return container
  end
  model:SetAllPoints()
  model:EnableMouse(true)
  model:EnableMouseWheel(true)
  container.model = model

  local zoom, facing = 0, 0
  local function apply()
    if model.SetCamDistanceScale then
      model:SetCamDistanceScale(UI.ZoomScale(zoom))
    elseif model.SetPortraitZoom then
      model:SetPortraitZoom(zoom)
    end
    if model.SetFacing then
      model:SetFacing(facing)
    end
  end
  function container:Refresh()
    if model.SetUnit then
      model:SetUnit("player")
    end
    apply()
  end

  -- Drag with the left mouse button to turn the character around.
  local dragging, startX, startFacing
  model:SetScript("OnMouseDown", function(_, button)
    if button == "LeftButton" then
      dragging, startX, startFacing = true, GetCursorPosition(), facing
    end
  end)
  model:SetScript("OnMouseUp", function() dragging = false end)
  model:SetScript("OnHide", function() dragging = false end)
  model:SetScript("OnUpdate", function()
    if dragging then
      facing = UI.DragFacing(startFacing, startX, (GetCursorPosition()))
      apply()
    end
  end)
  model:SetScript("OnMouseWheel", function(_, delta)
    zoom = UI.ClampZoom(zoom + (delta > 0 and ZOOM_STEP or -ZOOM_STEP))
    apply()
  end)

  container:SetScript("OnShow", function(self) self:Refresh() end)
  return container
end
