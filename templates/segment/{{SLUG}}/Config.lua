-- Feature flag and settings for the {{TITLE}} module (WoW Forever).
{{GLOBAL}} = {{GLOBAL}} or {}

{{GLOBAL}}.Config = {
  -- Set to false to keep the addon installed but skip registering this segment.
  ENABLED = true,
  ADDON_NAME = "{{SLUG}}",
  -- Shown in status output when TOC ## Version: @project-version@ is not packaged yet.
  VERSION = "0.1.0",
  -- Level range covered by this module (inclusive).
  MIN_LEVEL = {{MIN}},
  MAX_LEVEL = {{MAX}},
}
