-- Character traits a plan can be made for (client tokens). Used by the planning window.
BracketCore = BracketCore or {}

local Core = BracketCore

Core.Traits = {
  FACTIONS = { "Alliance", "Horde" },
  CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" },
  -- Skyborne is playable for both factions with the same token (race IDs 95 Alliance, 96 Horde per
  -- Warcraft Wiki; the token is unverified in game: check with /dump UnitRace("player")). It has one
  -- entry per faction, so a race token can belong to more than one faction.
  RACES = {
    { token = "Human", faction = "Alliance" },
    { token = "Dwarf", faction = "Alliance" },
    { token = "NightElf", faction = "Alliance" },
    { token = "Gnome", faction = "Alliance" },
    { token = "Orc", faction = "Horde" },
    { token = "Scourge", faction = "Horde" },
    { token = "Tauren", faction = "Horde" },
    { token = "Troll", faction = "Horde" },
    { token = "Skyborne", faction = "Alliance" },
    { token = "Skyborne", faction = "Horde" },
  },
}

-- Classes each race can play. Baseline is the classic set plus the combinations the owner has confirmed
-- for Forever (Dwarf Shaman, Undead Paladin, Skyborne). Not verified against the client: a combination
-- missing here is never forced on anyone (see ClassesFor), but it is not offered either; add it here.
-- Skyborne differs per faction.
Core.Traits.RACE_CLASSES = {
  Human = { "WARRIOR", "PALADIN", "ROGUE", "PRIEST", "MAGE", "WARLOCK" },
  Dwarf = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN" },
  NightElf = { "WARRIOR", "HUNTER", "ROGUE", "PRIEST", "DRUID" },
  Gnome = { "WARRIOR", "ROGUE", "MAGE", "WARLOCK" },
  Orc = { "WARRIOR", "HUNTER", "ROGUE", "SHAMAN", "WARLOCK" },
  Scourge = { "WARRIOR", "PALADIN", "ROGUE", "PRIEST", "MAGE", "WARLOCK" },
  Tauren = { "WARRIOR", "HUNTER", "SHAMAN", "DRUID" },
  Troll = { "WARRIOR", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE" },
  Skyborne = {
    Alliance = { "WARRIOR", "HUNTER", "ROGUE", "DRUID", "SHAMAN", "MAGE" },
    Horde = { "WARRIOR", "HUNTER", "ROGUE", "DRUID", "SHAMAN" },
  },
}

--- Classes a race can play, in Traits.CLASSES order. faction matters for Skyborne only. An unknown race
--- gives all classes (nothing is hidden when we do not know). Pure.
function Core.Traits.ClassesFor(race, faction)
  local allowed = Core.Traits.RACE_CLASSES[race]
  if allowed and allowed.Alliance ~= nil or allowed and allowed.Horde ~= nil then
    allowed = allowed[faction]
  end
  if not allowed then
    local all = {}
    for _, class in ipairs(Core.Traits.CLASSES) do
      all[#all + 1] = class
    end
    return all
  end
  local list = {}
  for _, class in ipairs(Core.Traits.CLASSES) do
    for _, ok in ipairs(allowed) do
      if ok == class then
        list[#list + 1] = class
        break
      end
    end
  end
  return list
end

--- True when the race can play the class (unknown races allow everything). Pure.
function Core.Traits.ClassAllowed(race, class, faction)
  for _, value in ipairs(Core.Traits.ClassesFor(race, faction)) do
    if value == class then
      return true
    end
  end
  return false
end

--- True when the race token is playable for the faction (Skyborne for both).
function Core.Traits.RaceInFaction(token, faction)
  for _, race in ipairs(Core.Traits.RACES) do
    if race.token == token and race.faction == faction then
      return true
    end
  end
  return false
end

--- First faction of a known race token, or nil (use RaceInFaction when a race can be in both).
function Core.Traits.FactionOfRace(token)
  for _, race in ipairs(Core.Traits.RACES) do
    if race.token == token then
      return race.faction
    end
  end
  return nil
end
