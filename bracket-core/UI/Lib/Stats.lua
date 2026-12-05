-- Planned stats: sum what the planned gear gives and lay it out in character-screen sections.
-- Pure; the stat source is injected for tests. Values are bonuses from the gear only (no base
-- stats, no level or class conversion): ratings stay ratings, not percentages.
BracketCore = BracketCore or {}

local Core = BracketCore
local UI = Core.UI or {}
Core.UI = UI

local Stats = {}
UI.Stats = Stats

--- Our stat key -> client stat keys, tried in order; the first one an item has is used (so an item that
--- reports both a generic and a school-specific key is not counted twice). Unverified in Forever:
--- unknown keys simply give 0.
Stats.SOURCES = {
  strength = { "ITEM_MOD_STRENGTH_SHORT" },
  agility = { "ITEM_MOD_AGILITY_SHORT" },
  stamina = { "ITEM_MOD_STAMINA_SHORT" },
  intellect = { "ITEM_MOD_INTELLECT_SHORT" },
  spirit = { "ITEM_MOD_SPIRIT_SHORT" },
  armor = { "RESISTANCE0_NAME" },
  attackPower = { "ITEM_MOD_ATTACK_POWER_SHORT" },
  crit = { "ITEM_MOD_CRIT_RATING_SHORT", "ITEM_MOD_CRIT_MELEE_RATING_SHORT", "ITEM_MOD_CRIT_SPELL_RATING_SHORT" },
  haste = { "ITEM_MOD_HASTE_RATING_SHORT", "ITEM_MOD_HASTE_MELEE_RATING_SHORT", "ITEM_MOD_HASTE_SPELL_RATING_SHORT" },
  spellDamage = { "ITEM_MOD_SPELL_DAMAGE_DONE_SHORT", "ITEM_MOD_SPELL_POWER_SHORT" },
  spellHealing = { "ITEM_MOD_SPELL_HEALING_DONE_SHORT", "ITEM_MOD_SPELL_POWER_SHORT" },
  defense = { "ITEM_MOD_DEFENSE_SKILL_RATING_SHORT" },
  dodge = { "ITEM_MOD_DODGE_RATING_SHORT" },
  resArcane = { "RESISTANCE6_NAME" },
  resFire = { "RESISTANCE2_NAME" },
  resFrost = { "RESISTANCE4_NAME" },
  resNature = { "RESISTANCE3_NAME" },
  resShadow = { "RESISTANCE5_NAME" },
}

--- Spell school icons for the resistance rows (unverified in Forever).
Stats.RESISTANCE_ICONS = {
  resArcane = "Interface\\Icons\\Spell_Nature_WispSplode",
  resFire = "Interface\\Icons\\Spell_Fire_FlameBolt",
  resFrost = "Interface\\Icons\\Spell_Frost_FrostBolt02",
  resNature = "Interface\\Icons\\Spell_Nature_ResistNature",
  resShadow = "Interface\\Icons\\Spell_Shadow_ShadowBolt",
}

--- Primary attribute rows in display order.
Stats.ORDER = {
  { key = "strength", label = "STAT_STRENGTH" },
  { key = "agility", label = "STAT_AGILITY" },
  { key = "stamina", label = "STAT_STAMINA" },
  { key = "intellect", label = "STAT_INTELLECT" },
  { key = "spirit", label = "STAT_SPIRIT" },
}

--- Sum stats over item ids. getStats(id) returns a client stat table or nil (not cached yet).
--- Returns totals (every key of SOURCES present, default 0), the number of items counted and the
--- number of items whose stats were unknown. Pure.
function Stats.Sum(itemIds, getStats)
  local totals = {}
  for ourKey in pairs(Stats.SOURCES) do
    totals[ourKey] = 0
  end
  local counted, unknown = 0, 0
  for _, id in ipairs(itemIds or {}) do
    local stats = getStats(id)
    if type(stats) == "table" then
      counted = counted + 1
      for ourKey, clientKeys in pairs(Stats.SOURCES) do
        for _, clientKey in ipairs(clientKeys) do
          local value = stats[clientKey]
          if type(value) == "number" then
            totals[ourKey] = totals[ourKey] + value
            break
          end
        end
      end
    else
      unknown = unknown + 1
    end
  end
  return totals, counted, unknown
end

--- Damage range from a tooltip line such as "16 - 25 Damage", or nil. Pure.
function Stats.ParseDamageRange(text)
  if type(text) ~= "string" then
    return nil
  end
  local low, high = text:match("^%s*(%d+)%s*%-%s*(%d+)%s+Damage")
  if low then
    return tonumber(low), tonumber(high)
  end
  return nil
end

--- "16 - 25", or "-" when the range is unknown. Pure.
function Stats.FormatRange(low, high)
  if type(low) ~= "number" or type(high) ~= "number" then
    return "-"
  end
  return string.format("%d - %d", low, high)
end

local GREEN = { 0.12, 1, 0 }
local GREY = { 0.6, 0.6, 0.6 }

local function number(value)
  local color = value > 0 and GREEN or GREY
  return tostring(value), color[1], color[2], color[3]
end

--- The stat sections of the character screen for planned gear.
--- totals: result of Sum; ranges: { mainHand = {low, high} or nil, ranged = {low, high} or nil }.
--- Returns a list of { title = text, rows = { { label, value, r, g, b, icon } } }. Pure given Core:T.
function Stats.Describe(totals, ranges)
  ranges = ranges or {}
  local function row(label, key, suffix)
    local value, r, g, b = number(totals[key] or 0)
    return { label = Core:T(label) .. (suffix and (" " .. Core:T(suffix)) or ""), value = value, r = r, g = g, b = b }
  end
  local function range(label, pair)
    local low, high = nil, nil
    if pair then
      low, high = pair[1], pair[2]
    end
    return { label = Core:T(label), value = Stats.FormatRange(low, high), r = 1, g = 1, b = 1 }
  end

  local sections = {}
  local primary = { title = Core:T("SECTION_PRIMARY"), rows = {} }
  for _, stat in ipairs(Stats.ORDER) do
    primary.rows[#primary.rows + 1] = row(stat.label, stat.key)
  end
  sections[#sections + 1] = primary

  sections[#sections + 1] = { title = Core:T("SECTION_WEAPONS"), rows = {
    range("STAT_MAIN_HAND", ranges.mainHand),
    range("STAT_RANGED", ranges.ranged),
    row("STAT_ATTACK_POWER", "attackPower"),
  } }
  sections[#sections + 1] = { title = Core:T("SECTION_MODIFIERS"), rows = {
    row("STAT_CRIT", "crit", "STAT_RATING"),
    row("STAT_HASTE", "haste", "STAT_RATING"),
    row("STAT_SPELL_DAMAGE", "spellDamage"),
    row("STAT_SPELL_HEALING", "spellHealing"),
  } }
  sections[#sections + 1] = { title = Core:T("SECTION_DEFENSE"), rows = {
    row("STAT_DEFENSE", "defense", "STAT_RATING"),
    row("STAT_DODGE", "dodge", "STAT_RATING"),
    row("STAT_ARMOR", "armor"),
  } }
  local resistances = { title = Core:T("SECTION_RESISTANCES"), rows = {} }
  for _, spec in ipairs({
    { "resArcane", "STAT_ARCANE" }, { "resFire", "STAT_FIRE" }, { "resFrost", "STAT_FROST" },
    { "resNature", "STAT_NATURE" }, { "resShadow", "STAT_SHADOW" },
  }) do
    local r = row(spec[2], spec[1])
    r.icon = Stats.RESISTANCE_ICONS[spec[1]]
    resistances.rows[#resistances.rows + 1] = r
  end
  sections[#sections + 1] = resistances
  return sections
end
