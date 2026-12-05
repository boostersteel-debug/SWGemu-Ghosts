local sharedHK47 = SharedCreatureObjectTemplate:new {
    clientTemplateFileName = "object/mobile/som/shared_hk47.iff"
}
ObjectTemplates:addClientTemplate(sharedHK47, "object/mobile/som/shared_hk47.iff")
ObjectTemplates:addTemplate(sharedHK47:new {}, "object/mobile/som/hk47.iff")
