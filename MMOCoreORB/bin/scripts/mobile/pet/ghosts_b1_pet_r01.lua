ghosts_b1_pet_r01 = Creature:new {
	customName = "B1 Battle Droid",
	socialGroup = "",
	faction = "",
	level = 4,
	mobType = MOB_DROID,
	chanceHit = 0.24,
	damageMin = 182,
	damageMax = 191,
	baseXp = 0,
	baseHAM = 1500,
	baseHAMmax = 1500,
	armor = 0,
	resists = {0,0,0,0,0,0,0,-1,-1},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	pvpBitmask = ATTACKABLE,
	creatureBitmask = HERD,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = {
		"object/mobile/ghosts_b1_droid_r01.iff"
	},
	lootGroups = {},
	defaultAttack = "attack",

	-- Primary and secondary weapon should be different types (rifle/carbine, carbine/pistol, rifle/unarmed, etc)
	-- Unarmed should be put on secondary unless the mobile doesn't use weapons, in which case "unarmed" should be put primary and "none" as secondary
	primaryWeapon = "object/weapon/ranged/carbine/carbine_e11.iff",
	secondaryWeapon = "none",
	conversationTemplate = "",
}

CreatureTemplates:addCreatureTemplate(ghosts_b1_pet_r01, "ghosts_b1_pet_r01")
