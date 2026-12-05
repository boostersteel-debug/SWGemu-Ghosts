GatekeeperTrialConvoHandler = conv_handler:new {}

local STAGE_DELAY = 7 * 24 * 60 * 60
local RETRY_DELAY = 60 * 60

local function rsd(pPlayer, key)
    local value = readScreenPlayData(pPlayer, "HolocronJedi", key)
    return value == nil and "" or value
end

local function wsd(pPlayer, key, value)
    writeScreenPlayData(pPlayer, "HolocronJedi", key, tostring(value))
end

local function alignmentOf(pPlayer)
    return rsd(pPlayer, "jedi_alignment") == "dark" and "dark" or "light"
end

local function validGatekeeper(pPlayer, pNpc)
    local expectedID = tonumber(rsd(pPlayer, "gatekeeper_ghost_id")) or 0
    return pNpc ~= nil and expectedID == SceneObject(pNpc):getObjectID()
end

local function getScreen(pTemplate, id)
    return LuaConversationTemplate(pTemplate):getScreen(id)
end

local function formatTime(seconds)
    seconds = math.max(0, math.ceil(seconds or 0))
    local days = math.floor(seconds / 86400)
    seconds = seconds % 86400
    local hours = math.floor(seconds / 3600)
    local minutes = math.ceil((seconds % 3600) / 60)
    return days .. " day(s), " .. hours .. " hour(s), " .. minutes .. " minute(s)"
end

function GatekeeperTrialConvoHandler:getInitialScreen(pPlayer, pNpc, pConvoTemplate)
    if pPlayer == nil or pNpc == nil or pConvoTemplate == nil then return nil end
    if not validGatekeeper(pPlayer, pNpc) then return getScreen(pConvoTemplate, "not_ready") end

    local ready = rsd(pPlayer, "gatekeeper_conversation_ready")
    local status = rsd(pPlayer, "jedi_status")
    local alignment = alignmentOf(pPlayer)

    if ready == "padawan_trial" then return getScreen(pConvoTemplate, "intro") end
    if ready == "knight_trial" then
        local unlocked = tonumber(rsd(pPlayer, "padawan_unlocked_at")) or 0
        local bypass = rsd(pPlayer, "progression_timer_bypass_pending") == "1"
        if not bypass and (unlocked <= 0 or os.time() - unlocked < STAGE_DELAY) then
            return getScreen(pConvoTemplate, "context_stage_wait")
        end
        if rsd(pPlayer, "jedi_alignment_locked") == "1" then
            return getScreen(pConvoTemplate, "knight_trial_intro")
        end
        wsd(pPlayer, "knight_moral_score", 0)
        wsd(pPlayer, "knight_moral_question", 1)
        return getScreen(pConvoTemplate, "knight_intro")
    end
    if ready == "first_master" then
        local unlocked = tonumber(rsd(pPlayer, "knight_unlocked_at")) or 0
        local bypass = rsd(pPlayer, "progression_timer_bypass_pending") == "1"
        if not bypass and (unlocked <= 0 or os.time() - unlocked < STAGE_DELAY) then
            return getScreen(pConvoTemplate, "context_stage_wait")
        end
        local pGhost = CreatureObject(pPlayer):getPlayerObject()
        local rank = 0
        if pGhost ~= nil then rank = PlayerObject(pGhost):getFrsCouncilRank(alignment == "dark" and 2 or 1) end
        if rank < 10 then return getScreen(pConvoTemplate, "context_master_requirements") end
        local failed = tonumber(rsd(pPlayer, "master_trial_fail_time")) or 0
        if failed > 0 and os.time() - failed < RETRY_DELAY then
            return getScreen(pConvoTemplate, "context_first_cooldown")
        end
        return getScreen(pConvoTemplate, alignment == "dark" and "master_first_dark_intro" or "master_first_light_intro")
    end
    if ready == "final_master" then
        if rsd(pPlayer, "master_trial_phase1_done") ~= "1" then return getScreen(pConvoTemplate, "not_ready") end
        local unlocked = tonumber(rsd(pPlayer, "master_novice_unlocked_at")) or 0
        local bypass = rsd(pPlayer, "progression_timer_bypass_pending") == "1"
        if not bypass and (unlocked <= 0 or os.time() - unlocked < STAGE_DELAY) then
            return getScreen(pConvoTemplate, "context_final_timer")
        end
        local skill = alignment == "dark" and "jedi_dark_lord_10" or "jedi_grand_master_10"
        if not CreatureObject(pPlayer):hasSkill(skill) then return getScreen(pConvoTemplate, "context_missing_boxes") end
        return getScreen(pConvoTemplate, alignment == "dark" and "master_final_dark_intro" or "master_final_light_intro")
    end
    if status == "master" then
        return getScreen(pConvoTemplate, alignment == "dark" and "context_complete_dark" or "context_complete_light")
    end
    return getScreen(pConvoTemplate, "not_ready")
end

function GatekeeperTrialConvoHandler:runScreenHandlers(pConvoTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
    if pPlayer == nil or pNpc == nil or pConvScreen == nil then return pConvScreen end
    local screenID = LuaConversationScreen(pConvScreen):getScreenID()

    if screenID == "accept_trial" then
        local ready = rsd(pPlayer, "gatekeeper_conversation_ready")
        local status = rsd(pPlayer, "jedi_status")
        if validGatekeeper(pPlayer, pNpc) and ready == "padawan_trial" and
                status ~= "padawan" and status ~= "knight" and status ~= "master" and
                rsd(pPlayer, "padawan_test_active") ~= "1" and rsd(pPlayer, "padawan_mob_spawned") ~= "1" then
            wsd(pPlayer, "gatekeeper_conversation_ready", "")
            wsd(pPlayer, "padawan_test_done", "1")
            CreatureObject(pPlayer):sendSystemMessage("\\#FFFF00[The Force] \\#FFFFFFA dark presence answers the Gatekeeper's call. Your trial is beginning.")
            sendMail("The Gatekeeper", "Your Trial Awaits", "Seeker,\n\nA dark presence has been drawn to your awakening. Follow the waypoint and destroy it.\n\n- The Gatekeeper", CreatureObject(pPlayer):getFirstName())
            GatekeeperConversation:despawnGatekeeperNow(pPlayer)
            createEvent(1500, "GatekeeperConversation", "spawnTrialMob", pPlayer, "")
        end
    elseif screenID == "decline" then
        GatekeeperConversation:despawnGatekeeperNow(pPlayer)
    elseif screenID == "knight_q1_light" or screenID == "knight_q2_light" or screenID == "knight_q3_light" then
        wsd(pPlayer, "knight_moral_score", (tonumber(rsd(pPlayer, "knight_moral_score")) or 0) + 1)
    elseif screenID == "knight_q1_dark" or screenID == "knight_q2_dark" or screenID == "knight_q3_dark" then
        wsd(pPlayer, "knight_moral_score", (tonumber(rsd(pPlayer, "knight_moral_score")) or 0) - 1)
    elseif screenID == "knight_q4_light" or screenID == "knight_q4_dark" then
        local score = (tonumber(rsd(pPlayer, "knight_moral_score")) or 0) + (screenID == "knight_q4_light" and 1 or -1)
        wsd(pPlayer, "knight_moral_score", score)
        if score == 0 then return getScreen(pConvoTemplate, "knight_tie") end
        return getScreen(pConvoTemplate, score > 0 and "knight_result_light" or "knight_result_dark")
    elseif screenID == "knight_reconsider" then
        wsd(pPlayer, "knight_moral_score", 0)
        wsd(pPlayer, "knight_moral_question", 1)
        return getScreen(pConvoTemplate, "knight_q1")
    elseif screenID == "knight_accept_light" or screenID == "knight_accept_dark" then
        holocron_lock_knight_alignment(pPlayer, screenID == "knight_accept_dark" and "dark" or "light")
        return getScreen(pConvoTemplate, "knight_trial_intro")
    elseif screenID == "knight_trial_accept" then
        if validGatekeeper(pPlayer, pNpc) and rsd(pPlayer, "gatekeeper_conversation_ready") == "knight_trial" then
            wsd(pPlayer, "gatekeeper_conversation_ready", "")
            GatekeeperConversation:despawnGatekeeperNow(pPlayer)
            if alignmentOf(pPlayer) == "dark" then DarkEnclaveKnight:onTrialAccept(pPlayer) else LightEnclaveKnight:onTrialAccept(pPlayer) end
        end
    elseif screenID == "knight_trial_decline" or screenID == "master_first_decline" or screenID == "master_final_decline" then
        GatekeeperConversation:despawnGatekeeperNow(pPlayer)
    elseif screenID == "master_first_accept" then
        if validGatekeeper(pPlayer, pNpc) then
            wsd(pPlayer, "gatekeeper_conversation_ready", "")
            GatekeeperConversation:despawnGatekeeperNow(pPlayer)
            MasterTrial:acceptFirstTrialFromConversation(pPlayer)
        end
    elseif screenID == "master_final_accept" then
        if validGatekeeper(pPlayer, pNpc) then
            wsd(pPlayer, "gatekeeper_conversation_ready", "")
            GatekeeperConversation:despawnGatekeeperNow(pPlayer)
            MasterTrial:acceptFinalTrialFromConversation(pPlayer)
        end
    elseif screenID == "context_first_cooldown_detail" then
        local failed = tonumber(rsd(pPlayer, "master_trial_fail_time")) or 0
        local clone = LuaConversationScreen(pConvScreen):cloneScreen()
        LuaConversationScreen(clone):setDialogTextTU("You may challenge the clone again in " .. formatTime(math.max(0, RETRY_DELAY - (os.time() - failed))) .. ".")
        return clone
    elseif screenID == "context_final_timer_detail" then
        local unlocked = tonumber(rsd(pPlayer, "master_novice_unlocked_at")) or os.time()
        local clone = LuaConversationScreen(pConvScreen):cloneScreen()
        LuaConversationScreen(clone):setDialogTextTU("Your final preparation period has " .. formatTime(math.max(0, STAGE_DELAY - (os.time() - unlocked))) .. " remaining.")
        return clone
    elseif screenID == "context_stage_wait_detail" then
        local ready = rsd(pPlayer, "gatekeeper_conversation_ready")
        local key = ready == "knight_trial" and "padawan_unlocked_at" or "knight_unlocked_at"
        local unlocked = tonumber(rsd(pPlayer, key)) or os.time()
        local clone = LuaConversationScreen(pConvScreen):cloneScreen()
        LuaConversationScreen(clone):setDialogTextTU("You must continue training for " .. formatTime(math.max(0, STAGE_DELAY - (os.time() - unlocked))) .. ".")
        return clone
    end
    return pConvScreen
end
