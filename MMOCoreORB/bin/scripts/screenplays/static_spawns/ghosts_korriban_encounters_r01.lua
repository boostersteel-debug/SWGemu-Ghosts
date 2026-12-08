GhostsKorribanEncountersR01 = ScreenPlay:new {
    numberOfActs = 1,
    screenplayName = "GhostsKorribanEncountersR01"
}
registerScreenPlay("GhostsKorribanEncountersR01", true)
function GhostsKorribanEncountersR01:start()
    if not isZoneEnabled("korriban") then return end
    if spawnMobile("korriban", "darth_bane_korriban", 600, -1469, 0, -407, 0, 0) == nil then print("Korriban: failed to spawn darth_bane_korriban") end
    if spawnMobile("korriban", "revan_korriban", 600, -1525, 0, -674, 0, 0) == nil then print("Korriban: failed to spawn revan_korriban") end
    if spawnMobile("korriban", "sith_sorcerer_korriban", 600, -1462, 0, -402, 180, 0) == nil then print("Korriban: failed to spawn sith_sorcerer_korriban") end
    if spawnSceneObject("korriban", "object/tangible/terminal/terminal_mission.iff", -1742, 91, -641, 0, 0) == nil then
        print("Korriban: failed to spawn neutral mission terminal")
    end
end
