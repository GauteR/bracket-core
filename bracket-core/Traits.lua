-- Character traits a plan can be made for (client tokens). Used by the planning window.
BracketCore = BracketCore or {}

local Core = BracketCore

Core.Traits = {
  FACTIONS = { "Alliance", "Horde" },
  CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" },
  -- Unverified: the UnitRace tokens for the Skyborne branches are not known yet (see MEMORIES.md),
  -- so they are left out until checked with /dump UnitRace("player").
  RACES = {
    { token = "Human", faction = "Alliance" },
    { token = "Dwarf", faction = "Alliance" },
    { token = "NightElf", faction = "Alliance" },
    { token = "Gnome", faction = "Alliance" },
    { token = "Orc", faction = "Horde" },
    { token = "Scourge", faction = "Horde" },
    { token = "Tauren", faction = "Horde" },
    { token = "Troll", faction = "Horde" },
  },
}

--- Faction of a known race token, or nil.
function Core.Traits.FactionOfRace(token)
  for _, race in ipairs(Core.Traits.RACES) do
    if race.token == token then
      return race.faction
    end
  end
  return nil
end
