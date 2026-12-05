-- Player-pet creature templates. These are separate from the existing world
-- boss/NPC definitions so pet droids cannot inherit boss loot or XP.

local customDroidPets = {
	{key = "cww8_battle_droid", name = "CWW8 Battle Droid"},
	{key = "cww8a_battle_droid", name = "CWW8A Battle Droid"},
	{key = "hk47", name = "HK-47"},
	{key = "hk77", name = "HK-77"},
	{key = "8t88", name = "8T88"},
}

for _, definition in ipairs(customDroidPets) do
	local droid = Creature:new {
		customName = definition.name,
		socialGroup = "",
		faction = "",
		mobType = MOB_DROID,
		level = 10,
		chanceHit = 0.45,
		damageMin = 180,
		damageMax = 240,
		baseXp = 0,
		baseHAM = 5000,
		baseHAMmax = 5500,
		armor = 1,
		resists = {25, 25, 25, 25, 25, 25, 25, -1, -1},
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
		templates = {"object/mobile/som/" .. definition.key .. ".iff"},
		lootGroups = {},
		defaultAttack = "attack",
		defaultWeapon = "object/weapon/ranged/droid/droid_probot_ranged.iff",
		conversationTemplate = "",
	}

	CreatureTemplates:addCreatureTemplate(droid, definition.key .. "_pet")
end

