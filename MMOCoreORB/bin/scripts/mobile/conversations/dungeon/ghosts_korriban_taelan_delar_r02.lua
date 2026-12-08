-- Fallback for the original missing dialogue table. Keep the legacy waypoint trigger.
local convo = ConvoTemplate:new {
  initialScreen = "taelan_delar_start",
  templateType = "Lua",
  luaClassHandler = "taelan_delar_convo_handler",
  screens = {}
}
local intro = ConvoScreen:new {
  id = "taelan_delar_start",
  leftDialog = "",
  customDialogText = "If you're surveying Korriban, I can mark Lake Adas on your datapad.",
  stopConversation = "false",
  options = {{"Mark Lake Adas.", "opt5a"}, {"Not now.", "leave"}}
}
local location = ConvoScreen:new {
  id = "opt5a",
  leftDialog = "",
  customDialogText = "The Lake Adas waypoint is marked on your datapad.",
  stopConversation = "true",
  options = {}
}
local finish = ConvoScreen:new {
  id = "leave",
  leftDialog = "",
  customDialogText = "Very well.",
  stopConversation = "true",
  options = {}
}
convo:addScreen(intro)
convo:addScreen(location)
convo:addScreen(finish)
addConversationTemplate("taelan_delar", convo)
