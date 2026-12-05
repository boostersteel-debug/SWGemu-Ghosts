local ghosts_endgame_pureblood_weapon_r01 = {"object/weapon/melee/sword/crafted_saber/sword_lightsaber_one_handed_gen4.iff"}
addWeapon("ghosts_endgame_pureblood_weapon_r01", ghosts_endgame_pureblood_weapon_r01)
local ghosts_endgame_rakata_weapon_r01 = {"object/weapon/ranged/rifle/rifle_t21.iff"}
addWeapon("ghosts_endgame_rakata_weapon_r01", ghosts_endgame_rakata_weapon_r01)

ghosts_pureblood_female_elite_r01 = Creature:new {
 customName = "Sith Pureblood Honor Guard",
 mobType = MOB_NPC,
 socialGroup = "ghosts_pureblood_elites",
 faction = "",
 level = 125,
 chanceHit = 4.2,
 damageMin = 800,
 damageMax = 1350,
 baseXp = 12000,
 baseHAM = 55000,
 baseHAMmax = 65000,
 armor = 2,
 resists = {55,60,35,45,40,55,40,40,55},
 pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
 creatureBitmask = KILLER,
 optionsBitmask = AIENABLED,
 diet = HERBIVORE,
 templates = {"object/mobile/ghosts_pureblood_female_elite_r01.iff"},
 primaryWeapon = "ghosts_endgame_pureblood_weapon_r01",
 secondaryWeapon = "none",
 primaryAttacks = merge(lightsabermaster,forcepowermaster),
 secondaryAttacks = {},
 lootGroups = {
  {groups = {{group = "weapons_all", chance = 6000000}, {group = "armor_attachments", chance = 4000000}}, lootChance = 10000000},
  {groups = {{group = "color_crystals", chance = 10000000}}, lootChance = 1500000}
 }
}
CreatureTemplates:addCreatureTemplate(ghosts_pureblood_female_elite_r01, "ghosts_pureblood_female_elite_r01")

ghosts_pureblood_male_elite_r01 = Creature:new {
 customName = "Sith Pureblood Honor Guard",
 mobType = MOB_NPC,
 socialGroup = "ghosts_pureblood_elites",
 faction = "",
 level = 125,
 chanceHit = 4.2,
 damageMin = 800,
 damageMax = 1350,
 baseXp = 12000,
 baseHAM = 55000,
 baseHAMmax = 65000,
 armor = 2,
 resists = {55,60,35,45,40,55,40,40,55},
 pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
 creatureBitmask = KILLER,
 optionsBitmask = AIENABLED,
 diet = HERBIVORE,
 templates = {"object/mobile/ghosts_pureblood_male_elite_r01.iff"},
 primaryWeapon = "ghosts_endgame_pureblood_weapon_r01",
 secondaryWeapon = "none",
 primaryAttacks = merge(lightsabermaster,forcepowermaster),
 secondaryAttacks = {},
 lootGroups = {
  {groups = {{group = "weapons_all", chance = 6000000}, {group = "armor_attachments", chance = 4000000}}, lootChance = 10000000},
  {groups = {{group = "color_crystals", chance = 10000000}}, lootChance = 1500000}
 }
}
CreatureTemplates:addCreatureTemplate(ghosts_pureblood_male_elite_r01, "ghosts_pureblood_male_elite_r01")

ghosts_rakata_female_elite_r01 = Creature:new {
 customName = "Rakata War Veteran",
 mobType = MOB_NPC,
 socialGroup = "ghosts_rakata_elites",
 faction = "",
 level = 120,
 chanceHit = 4.0,
 damageMin = 700,
 damageMax = 1250,
 baseXp = 12000,
 baseHAM = 50000,
 baseHAMmax = 60000,
 armor = 2,
 resists = {55,50,60,35,50,40,40,45,40},
 pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
 creatureBitmask = KILLER,
 optionsBitmask = AIENABLED,
 diet = HERBIVORE,
 templates = {"object/mobile/ghosts_rakata_female_elite_r01.iff"},
 primaryWeapon = "ghosts_endgame_rakata_weapon_r01",
 secondaryWeapon = "none",
 primaryAttacks = riflemanmaster,
 secondaryAttacks = {},
 lootGroups = {
  {groups = {{group = "weapons_all", chance = 6000000}, {group = "armor_attachments", chance = 4000000}}, lootChance = 10000000},
  {groups = {{group = "rifles", chance = 10000000}}, lootChance = 1500000}
 }
}
CreatureTemplates:addCreatureTemplate(ghosts_rakata_female_elite_r01, "ghosts_rakata_female_elite_r01")

ghosts_rakata_male_elite_r01 = Creature:new {
 customName = "Rakata War Veteran",
 mobType = MOB_NPC,
 socialGroup = "ghosts_rakata_elites",
 faction = "",
 level = 120,
 chanceHit = 4.0,
 damageMin = 700,
 damageMax = 1250,
 baseXp = 12000,
 baseHAM = 50000,
 baseHAMmax = 60000,
 armor = 2,
 resists = {55,50,60,35,50,40,40,45,40},
 pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
 creatureBitmask = KILLER,
 optionsBitmask = AIENABLED,
 diet = HERBIVORE,
 templates = {"object/mobile/ghosts_rakata_male_elite_r01.iff"},
 primaryWeapon = "ghosts_endgame_rakata_weapon_r01",
 secondaryWeapon = "none",
 primaryAttacks = riflemanmaster,
 secondaryAttacks = {},
 lootGroups = {
  {groups = {{group = "weapons_all", chance = 6000000}, {group = "armor_attachments", chance = 4000000}}, lootChance = 10000000},
  {groups = {{group = "rifles", chance = 10000000}}, lootChance = 1500000}
 }
}
CreatureTemplates:addCreatureTemplate(ghosts_rakata_male_elite_r01, "ghosts_rakata_male_elite_r01")
