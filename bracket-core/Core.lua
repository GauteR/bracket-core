-- Addon bootstrap: slash command and status / summary output.
BracketCore = BracketCore or {}

local Core = BracketCore

--- Status lines: core version, loaded segments, and the segment for the player's level.
--- playerLevel is optional (defaults to the player's level via GameAPI).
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

  if playerLevel == nil then
    playerLevel = self.GameAPI:GetLevel()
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

--- Summary lines for a segment (default: the player's current one).
function Core:GetSummaryLines(segmentId)
  local summary, err = self.Planner.GetSummary(segmentId)
  if not summary then
    return { err or self:T("SUMMARY_NONE") }
  end
  local segment
  for _, candidate in ipairs(self:GetSegments()) do
    if candidate.id == summary.segmentId then
      segment = candidate
    end
  end
  local lines = {
    self:T("SUMMARY_HEADER", segment.minLevel, segment.maxLevel, summary.done, summary.total, summary.percent),
  }
  for _, listName in ipairs(self.Model.LISTS) do
    lines[#lines + 1] = self:T("SUMMARY_LIST", listName, summary[listName].done, summary[listName].total)
  end
  return lines
end

function Core:PrintStatus()
  for _, line in ipairs(self:GetStatusLines()) do
    self:Print(line)
  end
end

function Core:PrintSummary()
  for _, line in ipairs(self:GetSummaryLines()) do
    self:Print(line)
  end
end

--- Slash command dispatcher (exposed for tests).
function Core:HandleSlash(input)
  local sub = (input or ""):match("^%s*(%S*)"):lower()
  if sub == "" or sub == "status" then
    self:PrintStatus()
  elseif sub == "summary" then
    self:PrintSummary()
  else
    self:Print(self:T("SLASH_HELP"))
  end
end

if Core.Config.ENABLED and type(SlashCmdList) == "table" then
  SLASH_BRACKET_CORE1 = Core.Config.SLASH_COMMAND
  SlashCmdList["BRACKET_CORE"] = function(input)
    Core:HandleSlash(input)
  end
end
