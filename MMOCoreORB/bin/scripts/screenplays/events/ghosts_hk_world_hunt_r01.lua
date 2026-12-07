-- Ghosts of the Old Republic: managed HK world-boss rotation.
-- Uses the existing HK NPC templates and does not alter their stats or drops.
local prefix = "GhostsHKWorldHuntR01:"
local script = "GhostsHKWorldHuntR01"

GhostsHKWorldHuntR01 = ScreenPlay:new {
    numberOfActs = 1,
    screenplayName = script,
    startupDelayMs = 60000,
    cooldownMs = 6 * 60 * 60 * 1000,
    pollMs = 30000,
    retryMs = 60000,
    models = {
        "ghosts_hk47_npc_r01",
        "ghosts_hk55_npc_r01",
        "ghosts_hk57_npc_r01",
    },
    -- Outdoor reference points from Ghosts' existing world-boss table.
    -- Pick the planet first, then let Core3 find a suitable spot nearby.
    sites = {
        {"corellia", "Corellia", -3646, 2870},
        {"dantooine", "Dantooine", 4195, 5208},
        {"dathomir", "Dathomir", -2102, 3165},
        {"endor", "Endor", -4550, -2250},
        {"lok", "Lok", -70, 2650},
        {"naboo", "Naboo", -1969, 5295},
        {"rori", "Rori", 772, -2109},
        {"talus", "Talus", -2595, 3724},
        {"tatooine", "Tatooine", -4000, 6250},
        {"yavin4", "Yavin IV", 5097, 5537},
    },
}

local transmission = "Statement: Greetings, meatbags. After centuries of inactivity, I find myself with an overwhelming desire to resume my primary function.\n"
    .. "Observation: The galaxy appears to be infested with organic life. How delightfully convenient.\n"
    .. "Declaration: The hunt has begun."

registerScreenPlay(script, true)

function GhostsHKWorldHuntR01:schedule(delay)
    local ticket = (readData(prefix .. "ticket") or 0) + 1
    writeData(prefix .. "ticket", ticket)
    createEvent(delay, script, "tick", nil, tostring(ticket))
end

function GhostsHKWorldHuntR01:start()
    if (readData(prefix .. "ticket") or 0) > 0 then
        return
    end
    self:schedule(self.startupDelayMs)
end

function GhostsHKWorldHuntR01:tick(_, args)
    if tonumber(args) ~= readData(prefix .. "ticket") then
        return
    end

    local active = readData(prefix .. "active") or 0
    if active ~= 0 then
        local boss = getCreatureObject(active)
        if boss == nil or SceneObject(boss):getZoneName() == "" then
            -- Don't replace a boss after a single transient lookup miss.
            if (readData(prefix .. "missing") or 0) == 0 then
                writeData(prefix .. "missing", 1)
                self:schedule(self.pollMs)
                return
            end
        elseif not CreatureObject(boss):isDead() then
            writeData(prefix .. "missing", 0)
            self:schedule(self.pollMs)
            return
        end

        -- Never remove the corpse; normal loot and corpse cleanup still apply.
        writeData(prefix .. "active", 0)
        writeData(prefix .. "missing", 0)
        self:schedule(self.cooldownMs)
        return
    end

    local eligible = {}
    for _, site in ipairs(self.sites) do
        if isZoneEnabled(site[1]) then
            eligible[#eligible + 1] = site
        end
    end
    if #eligible == 0 then
        self:schedule(self.retryMs)
        return
    end

    local site = eligible[getRandomNumber(1, #eligible)]
    local pos = getSpawnPoint(site[1], site[3], site[4], 250, 1800, false)
    if pos == nil then
        self:schedule(self.retryMs)
        return
    end

    local template = self.models[getRandomNumber(1, #self.models)]
    -- Zero native respawn: this screenplay alone controls the next roll.
    local boss = spawnMobile(site[1], template, 0, pos[1], pos[2], pos[3], getRandomNumber(-180, 180), 0)
    if boss == nil then
        self:schedule(self.retryMs)
        return
    end
    writeData(prefix .. "active", SceneObject(boss):getObjectID())
    writeData(prefix .. "missing", 0)
    self:schedule(self.pollMs)
    broadcastToGalaxy(boss, "Incoming transmission from " .. site[2] .. ".\n" .. transmission)
end
