-- Addon bootstrap: slash command and status output.
BracketCore = BracketCore or {}

local Core = BracketCore

local function Print(message)
  if DEFAULT_CHAT_FRAME then
    local prefix = (Core.L and Core.L.CHAT_PREFIX) or "PvP Brackets: "
    DEFAULT_CHAT_FRAME:AddMessage(prefix .. message)
  end
end

--- Status lines: core version, loaded segments, and the segment for the player's level.
--- playerLevel is optional (defaults to UnitLevel("player") when the client API exists).
function Core:GetStatusLines(playerLevel)
  local lines = {}
  lines[#lines + 1] = self:T("STATUS_HEADER", self.Config.VERSION)

  local segments = self:GetSegments()
  if #segments == 0 then
    lines[#lines + 1] = self:T("STATUS_NO_SEGMENTS")
  else
    for _, segment in ipairs(segments) do
      lines[#lines + 1] = self:T("STATUS_SEGMENT", segment.minLevel, segment.maxLevel, segment.addon or segment.id)
    end
  end

  if playerLevel == nil and type(UnitLevel) == "function" then
    playerLevel = UnitLevel("player")
  end
  if playerLevel then
    local current = self:GetSegmentForLevel(playerLevel)
    if current then
      lines[#lines + 1] = self:T("STATUS_CURRENT", playerLevel, current.minLevel, current.maxLevel)
    else
      lines[#lines + 1] = self:T("STATUS_NOT_COVERED", playerLevel)
    end
  end
  return lines
end

function Core:PrintStatus()
  for _, line in ipairs(self:GetStatusLines()) do
    Print(line)
  end
end

if Core.Config.ENABLED and type(SlashCmdList) == "table" then
  SLASH_BRACKET_CORE1 = Core.Config.SLASH_COMMAND
  SlashCmdList["BRACKET_CORE"] = function()
    Core:PrintStatus()
  end
end
