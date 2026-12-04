-- Callback registry for front-end modules, plus a thin client event frame.
-- Events: SEGMENT_REGISTERED(segment), SEGMENT_CHANGED(newSegmentOrNil, level), STATE_CHANGED().
BracketCore = BracketCore or {}

local Core = BracketCore
local callbacks = {}

--- Subscribe fn to an event. Returns fn so callers can unregister it later.
function Core:RegisterCallback(event, fn)
  if type(event) ~= "string" or type(fn) ~= "function" then
    return nil
  end
  callbacks[event] = callbacks[event] or {}
  table.insert(callbacks[event], fn)
  return fn
end

function Core:UnregisterCallback(event, fn)
  local list = callbacks[event]
  if not list then
    return false
  end
  for i, existing in ipairs(list) do
    if existing == fn then
      table.remove(list, i)
      return true
    end
  end
  return false
end

--- Call all subscribers; a failing subscriber never breaks the others.
function Core:Fire(event, ...)
  local list = callbacks[event]
  if not list then
    return
  end
  local snapshot = {}
  for i, fn in ipairs(list) do
    snapshot[i] = fn
  end
  for _, fn in ipairs(snapshot) do
    pcall(fn, ...)
  end
end

--- Remove all subscribers (used by tests).
function Core:ResetCallbacks()
  callbacks = {}
end

local lastSegmentId

--- Translate a client event into core events. Exposed so tests can drive it without a frame.
function Core:HandleClientEvent(event, ...)
  if event == "PLAYER_LEVEL_UP" then
    local level = ...
    local segment = type(level) == "number" and self:GetSegmentForLevel(level) or nil
    local id = segment and segment.id or nil
    if id ~= lastSegmentId then
      lastSegmentId = id
      self:Fire("SEGMENT_CHANGED", segment, level)
    end
  end
  self:Fire("STATE_CHANGED")
end

local CLIENT_EVENTS = {
  "PLAYER_LEVEL_UP",
  "PLAYER_EQUIPMENT_CHANGED",
  "BAG_UPDATE_DELAYED",
  "QUEST_LOG_UPDATE",
}

if Core.Config.EVENTS_ENABLED and type(CreateFrame) == "function" then
  local frame = CreateFrame("Frame")
  for _, event in ipairs(CLIENT_EVENTS) do
    frame:RegisterEvent(event)
  end
  frame:SetScript("OnEvent", function(_, event, ...)
    Core:HandleClientEvent(event, ...)
  end)
  Core.EventFrame = frame
end
