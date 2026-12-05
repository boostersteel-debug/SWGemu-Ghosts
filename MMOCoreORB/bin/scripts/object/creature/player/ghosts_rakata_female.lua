object_creature_player_ghosts_rakata_female = object_creature_player_shared_ghosts_rakata_female:new {
	baseHAM = { 0, 0, 0, 200, 200, 450, 0, 0, 50 },
	gameObjectType = 1033,
	groundZoneComponent = "PlayerZoneComponent",
	spaceZoneComponent = "PlayerSpaceZoneComponent",
	objectMenuComponent = "PlayerObjectMenuComponent",
	containerComponent = "PlayerContainerComponent",
	pvpStatusBitmask = PLAYER,
	templateType = PLAYERCREATURE,
	childObjects = {
		{templateFile = "object/player/player.iff", x = 0, z = 0, y = 0, ox = 0, oy = 0, oz = 0, ow = 0, cellid = -1, containmentType = 4},
		{templateFile = "object/tangible/inventory/character_inventory.iff", x = 0, z = 0, y = 0, ox = 0, oy = 0, oz = 0, ow = 0, cellid = -1, containmentType = 4},
		{templateFile = "object/tangible/datapad/character_datapad.iff", x = 0, z = 0, y = 0, ox = 0, oy = 0, oz = 0, ow = 0, cellid = -1, containmentType = 4},
		{templateFile = "object/tangible/mission_bag/mission_bag.iff", x = 0, z = 0, y = 0, ox = 0, oy = 0, oz = 0, ow = 0, cellid = -1, containmentType = 4},
		{templateFile = "object/weapon/melee/unarmed/unarmed_default_player.iff", x = 0, z = 0, y = 0, ox = 0, oy = 0, oz = 0, ow = 0, cellid = -1, containmentType = 4},
		{templateFile = "object/tangible/bank/character_bank.iff", x = 0, z = 0, y = 0, ox = 0, oy = 0, oz = 0, ow = 0, cellid = -1, containmentType = 4}
	},
	defaultLanguage = 1,
	startingItems = { },
	startingSkills = { "species_ghosts_rakata", "social_language_basic_comprehend", "social_language_basic_speak" , "social_language_rodian_comprehend", "social_language_rodian_speak" }
}

ObjectTemplates:addTemplate(object_creature_player_ghosts_rakata_female, "object/creature/player/ghosts_rakata_female.iff")
