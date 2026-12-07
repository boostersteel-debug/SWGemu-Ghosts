local hk47 = Creature:new {
    customName = "HK-47",
    socialGroup = "",
    faction = "",
    level = 250,
    mobType = MOB_DROID,
    chanceHit = 25.0,
    damageMin = 2250,
    damageMax = 3470,
    baseXp = 25000,
    baseHAM = 950000,
    baseHAMmax = 950000,
    armor = 1,
    resists = {85,85,85,85,85,85,85,85,-1},
    pvpBitmask = ATTACKABLE,
    creatureBitmask = STALKER,
    optionsBitmask = AIENABLED,
    diet = HERBIVORE,
    templates = {"object/mobile/ghosts_hk47_npc_r01.iff"},
    lootGroups = {
		{groups = {{group = "ghosts_hk_chassis_r01_drop", chance = 10000000}}, lootChance = 2500000},
		{groups = {{group = "ghosts_hk_assassin_brain_r01_drop", chance = 10000000}}, lootChance = 2500000},
		{groups = {{group = "ghosts_hk47_schematic_r01", chance = 10000000}}, lootChance = 100000},},
    primaryWeapon = "object/weapon/ranged/rifle/rifle_e11.iff",
    secondaryWeapon = "none",
    primaryAttacks = riflemanmaster,
    secondaryAttacks = {}
}
CreatureTemplates:addCreatureTemplate(hk47,"ghosts_hk47_npc_r01")
