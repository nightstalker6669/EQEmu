local config = require("final_rof_progression_config")
local M = {}

local function words(e)
    return tostring(e.message or ""):lower():match("^%s*(.-)%s*[!?.]*%s*$")
end

local function link(word)
    return eq.say_link(word, false, word)
end

local function public(zone)
    return eq.get_zone_id() == zone and eq.get_zone_instance_id() == 0 and eq.get_zone_instance_version() == 0
end

local function earned(client, row)
    if row.prior and not client:IsTaskCompleted(row.prior) then
        return false
    end
    if row.id == 3040552 and (not client:IsTaskCompleted(3040547) or not client:IsTaskCompleted(3040494)) then
        return false
    end
    if row.id == 3040564 and client:GetCharacterFactionLevel(1802) <= 0 then
        return false
    end
    if row.partisan and not client:HasCompletedAchievement(row.partisan) then
        if row.partisan ~= 2075225 then
            return false
        end
        for _, prerequisite in ipairs({910000,910021,910023,910024,910025,910026}) do
            if not client:IsTaskCompleted(prerequisite) then
                return false
            end
        end
    end
    return true
end

local function assigned(client, row)
    return row.version and client:IsTaskActive(row.id) and
        client:GetSharedTaskInstanceID(row.id, row.zone, row.version) ~= 0
end

function M.request(e, npc, legacy)
    local routes = config.givers[npc]
    if not routes or not e.other or not e.other.valid then
        return false
    end
    local client, phrase = e.other, words(e)
    if not public(routes.zone) or e.self:GetSpawnPointID() ~= routes.spawn then
        return false
    end
    for _, row in ipairs(routes) do
        if row.entry == phrase and assigned(client, row) then
            client:MovePCDynamicZone(row.zone, row.version)
            return true
        end
    end
    local locked_entry = false
    for _, row in ipairs(routes) do
        if row.word == phrase then
            if client:IsTaskActive(row.id) then
                e.self:Say(row.active)
            elseif not earned(client, row) then
                e.self:Say(row.locked)
            elseif row.version or row.repeatable or not client:IsTaskCompleted(row.id) then
                eq.task_selector({row.id})
            else
                e.self:Say("You have already filed that report.")
            end
            return true
        end
        locked_entry = locked_entry or row.entry == phrase
    end
    if locked_entry and not legacy then
        e.self:Say("I only send members of the group holding that assignment.")
        return true
    end
    if phrase ~= "hero" and (not phrase:match("^hail") or legacy) then
        return false
    end
    for _, row in ipairs(routes) do
        if assigned(client, row) then
            e.self:Say("Say " .. link(row.entry) .. " when you are ready to enter your assignment.")
            return true
        end
        if not row.version and client:IsTaskActive(row.id) then
            e.self:Say(row.active)
            return true
        end
    end
    local hints = {}
    for _, row in ipairs(routes) do
        if earned(client, row) and (row.version or not client:IsTaskCompleted(row.id)) then
            hints[#hints+1] = link(row.word)
        end
    end
    if #hints > 0 then
        e.self:Say("For an assignment, ask about " .. table.concat(hints, " or ") .. ".")
    else
        e.self:Say("I need the earlier work completed before I can send you farther.")
    end
    return true
end

function M.city_proximity(e)
    if not public(763) or e.self:GetSpawnPointID() ~= 304105372 then
        return
    end
    local x,y,z = e.self:GetX(), e.self:GetY(), e.self:GetZ()
    eq.set_proximity(x-13, x+13, y-13, y+13, z-5, z+5)
end

function M.city_entry(e)
    local client = e.other
    if public(763) and e.self:GetSpawnPointID() == 304105372 and client and client.valid and
        client:GetLevel() >= 85 and not client:IsTaskActive(3040542) and not client:IsTaskCompleted(3040542) then
        client:AssignTask(3040542, e.self:GetID(), true)
    end
end

function M.guide(e, task)
    local row = config.missions[task]
    local client, instance = e.other, eq.get_zone_instance_id()
    if not row or not client or not client.valid or instance == 0 or eq.get_zone_id() ~= row.zone or
        eq.get_zone_instance_version() ~= row.version or e.self:GetSpawnPointID() ~= row.guide then
        return
    end
    local phrase = words(e)
    if phrase == "leave" then
        local pad = row.return_pad
        client:MovePC(row.zone, pad[1], pad[2], pad[3], pad[4])
    elseif phrase:match("^hail") then
        if client:IsTaskActivityActive(task, 0) and
            client:GetSharedTaskInstanceID(task, row.zone, row.version) == instance then
            e.self:Say(row.briefing)
        else
            e.self:Say("You can open the cache when the journal marks it ready. Say " .. link("leave") .. " to return.")
        end
    end
end

function M.shield(e)
    local client, door = e.self, e.door
    if not public(755) or not door or not door.valid or door:GetDoorID() ~= 2 then
        return false
    end
    local dx,dy,dz = client:GetX()-door:GetX(),client:GetY()-door:GetY(),client:GetZ()-door:GetZ()
    if dx*dx + dy*dy + dz*dz > 30*30 then
        return false
    end
    local route = config.missions[3040560]
    if not route or not assigned(client, route) then
        client:Message(13, "The crystal will open only for a group Dirgen has assigned to challenge Zeixshi-Kar.")
        return true
    end
    client:MovePCDynamicZone(755, 22)
    return true
end

function M.kael_faction(e)
    local client, npc = e.other, e.self:GetNPCTypeID()
    if not public(754) or not client or not client.valid or not client:IsClient() or
        (npc ~= 754039 and npc ~= 754040) then
        return
    end

    local player = client:CastToClient()
    local faction = 1802
    local indifferent = tonumber(eq.get_rule("Faction:IndifferentlyFactionMinimum"))
    if not indifferent then
        return
    end
    -- Earn only enough standing to reach the two existing admission thresholds.
    local needed = math.max(1 - player:GetCharacterFactionLevel(faction),
        indifferent - player:GetModCharacterFactionLevel(faction))
    if needed <= 0 then
        return
    end
    -- The normal faction path adds the item heroic charisma bonus and applies the faction cap.
    local heroic_percent = math.max(0, math.floor(player:GetItemBonuses():HeroicCHA() / 5))
    local merit = math.min(1000, math.ceil(needed * 100 / (100 + heroic_percent)))
    -- Apply only Dragon Death Keep merit, without the separate rival faction associations.
    player:SetFactionLevel2(player:CharacterID(), faction, player:GetClass(), player:GetBaseRace(),
        player:GetDeity(), merit, 0)
end

return M
