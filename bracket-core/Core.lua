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
  local header = self:T("SUMMARY_HEADER", segment.minLevel, segment.maxLevel, summary.done, summary.total, summary.percent)
  if summary.preview then
    header = header .. self:T("SUMMARY_PREVIEW")
  end
  local lines = { header }
  for _, listName in ipairs(self.Model.LISTS) do
    lines[#lines + 1] = self:T("SUMMARY_LIST", listName, summary[listName].done, summary[listName].total)
  end
  return lines
end

--- Segment for a level number or a segment id, or nil.
function Core:ResolveSegment(value)
  local level = tonumber(value)
  if level then
    return self:GetSegmentForLevel(level)
  end
  for _, segment in ipairs(self:GetSegments()) do
    if segment.id == value then
      return segment
    end
  end
  return nil
end

function Core:PrintStatus()
  for _, line in ipairs(self:GetStatusLines()) do
    self:Print(line)
  end
end

function Core:PrintSummary(segmentId)
  for _, line in ipairs(self:GetSummaryLines(segmentId)) do
    self:Print(line)
  end
end

--- Slash command dispatcher (exposed for tests).
function Core:HandleSlash(input)
  local sub, arg = (input or ""):match("^%s*(%S*)%s*(%S*)")
  sub = sub:lower()
  if sub == "" or sub == "status" then
    self:PrintStatus()
  elseif sub == "window" or sub == "ui" then
    local ok, reason
    if self.Window then
      ok, reason = self.Window.Open()
    end
    if not ok then
      self:Print(self:T(reason or "UI_DISABLED"))
    end
  elseif sub == "summary" then
    if arg ~= "" then
      local segment = self:ResolveSegment(arg)
      if not segment then
        self:Print(self:T("ERR_UNKNOWN_SEGMENT", arg))
        return
      end
      self:PrintSummary(segment.id)
    else
      self:PrintSummary()
    end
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
