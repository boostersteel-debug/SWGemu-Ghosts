-- Complete custom droid deed -> control device -> mobile object chain.
-- The loaded droids.tre supplies valid custom mobile client templates but its
-- five files under tangible/deed are SCOT creature templates, not SHOT deed
-- templates.  Use the stock droid-deed shell until those client assets are
-- rebuilt; the spawned DroidObjects still use the authoritative custom models.

local customDroids = {
	{key = "cww8_battle_droid", name = "CWW8 Battle Droid", mobile = "object/mobile/som/shared_cww8_battle_droid.iff"},
	{key = "cww8a_battle_droid", name = "CWW8A Battle Droid", mobile = "object/mobile/som/shared_cww8a_battle_droid.iff"},
	{key = "hk47", name = "HK-47", mobile = "object/mobile/som/shared_hk47.iff"},
	{key = "hk77", name = "HK-77", mobile = "object/mobile/som/shared_hk77.iff"},
	{key = "8t88", name = "8T88", mobile = "object/mobile/som/shared_8t88.iff"},
}

for _, definition in ipairs(customDroids) do
	local controlPath = "object/intangible/pet/" .. definition.key .. "_pet.iff"
	local mobilePath = "object/mobile/som/" .. definition.key .. ".iff"

	local deed = object_tangible_deed_pet_deed_shared_deed_r2_basic:new {
		templateType = DROIDDEED,
		customName = definition.name .. " Droid Deed",
		controlDeviceObjectTemplate = controlPath,
		generatedObjectTemplate = mobilePath,
		mobileTemplate = definition.key .. "_pet",
		species = 204,
	}
	ObjectTemplates:addTemplate(deed, "object/tangible/deed/pet_deed/" .. definition.key .. ".iff")

	-- This is only the datapad icon. The controlled DroidObject below retains
	-- the authoritative custom model from droids.tre.
	-- Use the same datapad control-device shell as stock crafted ground droids.
	-- The generic r2 control is also used by ship-droid workflows and causes
	-- these custom units to be presented as ship droids rather than callable
	-- ground pets.
	local controlDevice = object_intangible_pet_shared_r2_crafted:new {}
	ObjectTemplates:addTemplate(controlDevice, controlPath)

	local sharedMobileName = "object_mobile_som_shared_" .. definition.key
	local sharedMobile = _G[sharedMobileName]

	if sharedMobile == nil then
		sharedMobile = SharedCreatureObjectTemplate:new {
			clientTemplateFileName = definition.mobile,
		}
		_G[sharedMobileName] = sharedMobile
		ObjectTemplates:addClientTemplate(sharedMobile, definition.mobile)
	end

	local mobile = sharedMobile:new {
		gameObjectType = 1026,
	}
	ObjectTemplates:addTemplate(mobile, mobilePath)
end
