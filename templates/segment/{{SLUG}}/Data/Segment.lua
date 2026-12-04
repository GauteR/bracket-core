-- Static data for levels {{MIN}}-{{MAX}}. Content tables are filled in later.
{{GLOBAL}} = {{GLOBAL}} or {}

{{GLOBAL}}.Segment = {
  id = "{{SEGID}}",
  addon = "{{SLUG}}",
  title = {{GLOBAL}}:T("SEGMENT_TITLE"),
  minLevel = {{MIN}},
  maxLevel = {{MAX}},
  -- Planned content (empty in the scaffold).
  gear = {},
  todo = {},
  shopping = {},
}
