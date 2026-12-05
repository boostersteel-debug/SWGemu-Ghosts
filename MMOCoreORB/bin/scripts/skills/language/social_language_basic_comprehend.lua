social_language_basic_comprehend = {
	skillName = "social_language_basic_comprehend",
	parentName = "social_language",
	graphType = 4,
	godOnly = 0,
	title = 0,
	profession = 0,
	hidden = 0,
	moneyRequired = 0,
	pointsRequired = 0,
	skillsRequiredCount = 0,
	skillsRequired = {},
	preclusionSkills = {},
	xpType = "",
	xpCost = 0,
	xpCap = 0,
	missionsRequired = {},
	apprenticeshipsRequired = 0,
	statsRequired = {},
	speciesRequired = {},
	jediStateRequired = 0,
	skillAbility = {},
	-- Used by the travel-map purchase button. Every playable species receives
	-- this common starting skill, so the command must be present in the
	-- PlayerObject ability list for ordinary (non-privileged) characters.
	commands = {
		"purchaseTicket"
	},
	skillModifiers = {
		{ "language_basic_comprehend", 100 }
	},
	schematicsGranted = {},
	schematicsRevoked = {},
	searchable = 1
}

addSkill(social_language_basic_comprehend)
