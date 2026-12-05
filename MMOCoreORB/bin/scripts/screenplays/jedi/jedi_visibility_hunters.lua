-- Authoritative NPC bounty encounters for Ghosts of the Old Republic.
JediVisibilityHunters = ScreenPlay:new { numberOfActs = 1, screenPlayName = "JediVisibilityHunters" }
registerScreenPlay("JediVisibilityHunters", false)

local BH_MIN_MS, BH_MAX_MS = 30 * 60 * 1000, 90 * 60 * 1000
local ELITE_MS, POLL_MS = 2 * 60 * 60 * 1000, 10000

local function k(p, kind, suffix)
    return "NpcHunter:" .. SceneObject(p):getObjectID() .. ":" .. kind .. ":" .. suffix
end

local function visibility(p)
    local ghost = CreatureObject(p):getPlayerObject()
    return ghost ~= nil and PlayerObject(ghost):getVisibility() or 0
end

local function rank(p)
    if CreatureObject(p):hasSkill("force_rank_light_master") or CreatureObject(p):hasSkill("force_rank_dark_master") then return 11 end
    for i = 10, 1, -1 do
        local box = string.format("rank_%02d", i)
        if CreatureObject(p):hasSkill("force_rank_light_" .. box) or CreatureObject(p):hasSkill("force_rank_dark_" .. box) then return i end
    end
    if CreatureObject(p):hasSkill("force_rank_light_novice") or CreatureObject(p):hasSkill("force_rank_dark_novice") then return 0 end
    return -1
end

local function isJedi(p)
    return p ~= nil and (CreatureObject(p):hasSkill("force_title_jedi_rank_01") or
        CreatureObject(p):hasSkill("force_title_jedi_rank_02") or CreatureObject(p):hasSkill("force_title_jedi_rank_03"))
end

local function isElite(p)
    return CreatureObject(p):hasSkill("jedi_grand_master_novice") or CreatureObject(p):hasSkill("jedi_grand_master_master") or
        CreatureObject(p):hasSkill("jedi_dark_lord_novice") or CreatureObject(p):hasSkill("jedi_dark_lord_master")
end

local function eligible(p)
    return isJedi(p) and isPlayerOnBountyList(p)
end

local function spawnNear(p, template, i)
    local zone = SceneObject(p):getZoneName()
    if zone == nil or zone == "" then return nil end
    local angle = (i - 1) * math.pi * 2 / 10
    local distance = 28 + ((i - 1) % 3) * 4
    return spawnMobile(zone, template, 0,
        SceneObject(p):getWorldPositionX() + math.cos(angle) * distance,
        SceneObject(p):getWorldPositionZ(),
        SceneObject(p):getWorldPositionY() + math.sin(angle) * distance,
        math.random(0, 359), 0)
end

local function engage(hunter, target)
    AiAgent(hunter):setDefender(target)
    CreatureObject(hunter):engageCombat(target)
end

function JediVisibilityHunters:isActive(p, kind)
    local count = readData(k(p, kind, "count")) or 0
    for i = 1, count do
        local id = readData(k(p, kind, "id" .. i))
        local mob = id ~= nil and id ~= 0 and getSceneObject(id) or nil
        if mob ~= nil and not CreatureObject(mob):isDead() then return true end
    end
    return false
end

function JediVisibilityHunters:removeWaypoint(p, kind)
    local id = readData(k(p, kind, "waypoint"))
    local ghost = CreatureObject(p):getPlayerObject()
    if id ~= nil and id ~= 0 and ghost ~= nil then PlayerObject(ghost):removeWaypoint(id, true) end
    writeData(k(p, kind, "waypoint"), 0)
end

function JediVisibilityHunters:cleanup(p, kind)
    if p == nil then return end
    local count = readData(k(p, kind, "count")) or 0
    for i = 1, count do
        local id = readData(k(p, kind, "id" .. i))
        local mob = id ~= nil and id ~= 0 and getSceneObject(id) or nil
        if mob ~= nil and not CreatureObject(mob):isDead() then SceneObject(mob):destroyObjectFromWorld() end
        writeData(k(p, kind, "id" .. i), 0)
    end
    self:removeWaypoint(p, kind)
    writeData(k(p, kind, "count"), 0)
    writeStringData(k(p, kind, "zone"), "")
end

function JediVisibilityHunters:spawnGroup(p, kind, template, count, name, callback)
    if p == nil or self:isActive(p, kind) then return false end
    self:cleanup(p, kind)
    local first, spawned = nil, 0
    for i = 1, count do
        local mob = spawnNear(p, template, i)
        if mob ~= nil then
            spawned = spawned + 1
            first = first or mob
            SceneObject(mob):setCustomObjectName(name)
            writeData(k(p, kind, "id" .. spawned), SceneObject(mob):getObjectID())
            engage(mob, p)
        end
    end
    if spawned == 0 then return false end
    writeData(k(p, kind, "count"), spawned)
    writeStringData(k(p, kind, "zone"), SceneObject(p):getZoneName())
    local ghost = CreatureObject(p):getPlayerObject()
    if ghost ~= nil then
        writeData(k(p, kind, "waypoint"), PlayerObject(ghost):addWaypoint(SceneObject(p):getZoneName(), name, "",
            SceneObject(first):getWorldPositionX(), SceneObject(first):getWorldPositionY(), WAYPOINTRED, true, true, 0))
    end
    createObserver(OBJECTDESTRUCTION, "JediVisibilityHunters", callback, p)
    createEvent(POLL_MS, "JediVisibilityHunters", "poll", p, kind)
    return true
end

function JediVisibilityHunters:killedByGroup(p, killer, kind)
    if killer == nil then return false end
    local killerID = SceneObject(killer):getObjectID()
    for i = 1, (readData(k(p, kind, "count")) or 0) do
        if readData(k(p, kind, "id" .. i)) == killerID then return true end
    end
    return false
end

function JediVisibilityHunters:poll(p, kind)
    if p == nil then return end
    if SceneObject(p):getZoneName() ~= readStringData(k(p, kind, "zone")) then self:cleanup(p, kind); return end
    if self:isActive(p, kind) then createEvent(POLL_MS, "JediVisibilityHunters", "poll", p, kind); return end
    self:removeWaypoint(p, kind)
    writeData(k(p, kind, "count"), 0)
    if kind == "bh" then
        CreatureObject(p):awardExperience("gcw_skill_xp", 5000)
        CreatureObject(p):sendSystemMessage("\\#FFD700 The hunters are defeated, but the posted bounty remains active.")
        self:scheduleBountyHunter(p)
    elseif kind == "mando" then
        CreatureObject(p):awardExperience("gcw_skill_xp", 50000)
        CreatureObject(p):sendSystemMessage("\\#FFD700 The ten Mandalorians are defeated. Your permanent bounty remains.")
        self:scheduleMandalorians(p)
    else
        CreatureObject(p):awardExperience("gcw_skill_xp", 20000)
        CreatureObject(p):sendSystemMessage("\\#FF4444 Vader has withdrawn. The Empire will return.")
        self:scheduleVader(p)
    end
end

function JediVisibilityHunters:onBHTargetKilled(p, killer)
    if p == nil then return 1 end
    local npcKill = self:killedByGroup(p, killer, "bh")
    self:cleanup(p, "bh")
    if npcKill and not isElite(p) then
        if removePlayerFromBountyList(p) then
            CreatureObject(p):sendSystemMessage("\\#FF8C00 The NPC hunters fulfilled the contract. Your ordinary bounty was cleared.")
        end
        writeData(k(p, "bh", "enabled"), 0)
    elseif eligible(p) then
        self:scheduleBountyHunter(p)
    end
    return 1
end

function JediVisibilityHunters:onMandoTargetKilled(p, killer)
    if p ~= nil then self:cleanup(p, "mando"); self:scheduleMandalorians(p) end
    return 1
end

function JediVisibilityHunters:onVaderTargetKilled(p, killer)
    if p ~= nil then self:cleanup(p, "vader"); self:scheduleVader(p) end
    return 1
end

function JediVisibilityHunters:scheduleBountyHunter(p)
    if p ~= nil and eligible(p) then
        createEvent(BH_MIN_MS + math.random(0, BH_MAX_MS - BH_MIN_MS), "JediVisibilityHunters", "spawnBountyHunter", p, "")
    end
end

function JediVisibilityHunters:startBountyHunting(p)
    if p == nil or not eligible(p) or readData(k(p, "bh", "enabled")) == 1 then return end
    writeData(k(p, "bh", "enabled"), 1)
    self:scheduleBountyHunter(p)
    CreatureObject(p):sendSystemMessage("\\#FF8C00 An active contract bearing your name has reached the bounty hunter guild.")
end

function JediVisibilityHunters:spawnBountyHunter(p)
    if p == nil or readData(k(p, "bh", "enabled")) ~= 1 then return end
    if not eligible(p) then self:stopBountyHunting(p); return end
    if self:isActive(p, "bh") then return end
    local count, r, vis = 1, math.max(0, rank(p)), visibility(p)
    if r >= 3 or vis >= 100 then count = 2 end
    if r >= 6 or vis >= 150 then count = 3 end
    if r >= 9 or vis >= 200 then count = 5 end
    if self:spawnGroup(p, "bh", "jedi_bounty_hunter", count, "Guild Bounty Hunter", "onBHTargetKilled") then
        CreatureObject(p):sendSystemMessage("\\#FF8C00[Bounty Hunter]: Contract confirmed. Engage the target!")
    else self:scheduleBountyHunter(p) end
end

function JediVisibilityHunters:stopBountyHunting(p)
    if p == nil then return end
    self:cleanup(p, "bh")
    writeData(k(p, "bh", "enabled"), 0)
end

function JediVisibilityHunters:scheduleMandalorians(p)
    if p ~= nil and isElite(p) and readData(k(p, "mando", "enabled")) == 1 then
        createEvent(ELITE_MS, "JediVisibilityHunters", "spawnMandalorians", p, "")
    end
end

function JediVisibilityHunters:spawnMandalorians(p)
    if p == nil or not isElite(p) or readData(k(p, "mando", "enabled")) ~= 1 then return end
    if self:spawnGroup(p, "mando", "jedi_hunter_mandalorian", 10, "Mandalorian Jedi Hunter", "onMandoTargetKilled") then
        CreatureObject(p):sendSystemMessage("\\#FF8C00 A ten-warrior Mandalorian strike team has claimed your permanent contract.")
    else self:scheduleMandalorians(p) end
end

function JediVisibilityHunters:scheduleVader(p)
    if p ~= nil and isElite(p) and readData(k(p, "vader", "enabled")) == 1 then
        createEvent(ELITE_MS, "JediVisibilityHunters", "spawnVader", p, "")
    end
end

function JediVisibilityHunters:spawnVader(p)
    if p == nil or not isElite(p) or readData(k(p, "vader", "enabled")) ~= 1 then return end
    if self:spawnGroup(p, "vader", "imperial_darth_vader", 1, "Darth Vader", "onVaderTargetKilled") then
        CreatureObject(p):sendSystemMessage("\\#FF4444[Darth Vader]: Your defiance has attracted my personal attention.")
    else self:scheduleVader(p) end
end

function JediVisibilityHunters:checkFrsRank(p)
    if p == nil or not isElite(p) then return end
    if readData(k(p, "mando", "enabled")) ~= 1 then writeData(k(p, "mando", "enabled"), 1); self:scheduleMandalorians(p) end
    if readData(k(p, "vader", "enabled")) ~= 1 then writeData(k(p, "vader", "enabled"), 1); self:scheduleVader(p) end
end

function JediVisibilityHunters:checkVisibility(p)
    if p ~= nil and eligible(p) then self:startBountyHunting(p) end
    if p ~= nil then self:checkFrsRank(p) end
end

function JediVisibilityHunters:onPlayerLoggedIn(p)
    if p == nil then return end
    self:cleanup(p, "bh"); self:cleanup(p, "mando"); self:cleanup(p, "vader")
    writeData(k(p, "bh", "enabled"), 0)
    if eligible(p) then self:startBountyHunting(p) end
    if isElite(p) then
        writeData(k(p, "mando", "enabled"), 0); writeData(k(p, "vader", "enabled"), 0)
        self:checkFrsRank(p)
    end
end

function JediVisibilityHunters:onPlayerLoggedOut(p)
    if p == nil then return end
    self:cleanup(p, "bh"); self:cleanup(p, "mando"); self:cleanup(p, "vader")
    writeData(k(p, "bh", "enabled"), 0)
    writeData(k(p, "mando", "enabled"), 0)
    writeData(k(p, "vader", "enabled"), 0)
end
