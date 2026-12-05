-- No-loot DWB-strength Mandalorian used by the elite NPC bounty encounter.
jedi_hunter_mandalorian = Creature:new {
    objectName = "Mandalorian Jedi Hunter",
    randomNameType = NAME_GENERIC, randomNameTag = true, mobType = MOB_NPC,
    socialGroup = "jedi_hunters", faction = "", level = 121,
    chanceHit = 4, damageMin = 745, damageMax = 1200, baseXp = 11390,
    baseHAM = 50000, baseHAMmax = 50000, armor = 2,
    resists = {55,55,70,60,30,30,100,40,-1},
    meatType = "", meatAmount = 0, hideType = "", hideAmount = 0,
    boneType = "", boneAmount = 0, milk = 0, tamingChance = 0, ferocity = 0,
    pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
    creatureBitmask = KILLER, optionsBitmask = AIENABLED, diet = HERBIVORE,
    scale = 1.15, templates = {"object/mobile/dressed_death_watch_red.iff"},
    lootGroups = {}, primaryWeapon = "pirate_weapons_heavy", secondaryWeapon = "none",
    conversationTemplate = "", thrownWeapon = "thrown_weapons",
    primaryAttacks = merge(bountyhuntermaster, marksmanmaster, brawlermaster, tkamaster),
    secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(jedi_hunter_mandalorian, "jedi_hunter_mandalorian")
