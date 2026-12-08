do
    local t = SharedCreatureObjectTemplate:new {clientTemplateFileName = "object/mobile/som/shared_xandank.iff"}
    ObjectTemplates:addClientTemplate(t, "object/mobile/som/shared_xandank.iff")
    ObjectTemplates:addTemplate(t:new {}, "object/mobile/som/xandank.iff")
end
do
    local t = SharedCreatureObjectTemplate:new {clientTemplateFileName = "object/mobile/shared_col_forage_carnivorous_worm.iff"}
    ObjectTemplates:addClientTemplate(t, "object/mobile/shared_col_forage_carnivorous_worm.iff")
    ObjectTemplates:addTemplate(t:new {}, "object/mobile/col_forage_carnivorous_worm.iff")
end
do
    local t = SharedCreatureObjectTemplate:new {clientTemplateFileName = "object/mobile/shared_wod_mutant_rancor_boss.iff"}
    ObjectTemplates:addClientTemplate(t, "object/mobile/shared_wod_mutant_rancor_boss.iff")
    ObjectTemplates:addTemplate(t:new {}, "object/mobile/wod_mutant_rancor_boss.iff")
end
