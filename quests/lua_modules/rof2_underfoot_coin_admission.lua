local data = require("rof2_underfoot_coin_data")
local read = require("rof2_dodh_scene_receipts").read_one
local route = require("rof2_por_progression")
local M = { lockout = 5 * 24 * 60 * 60, minimum = 6, maximum = 54 }

function M.group_win(character, task)
    return read([[
        SELECT 1 FROM underfoot_tier67_attendance a
        JOIN completed_shared_tasks t ON t.id=a.shared_task_id AND t.task_id=a.task_id
        JOIN completed_shared_task_members m ON m.shared_task_id=t.id AND m.character_id=a.character_id
        WHERE a.character_id=? AND a.task_id=? AND t.completion_time>0 LIMIT 1
    ]], {character, task}) and true or false
end

function M.attends(character, spec)
    if spec.event ~= 0 then return true end
    return read("SELECT 1 FROM underfoot_brell_coin_flags WHERE character_id=?", {character}) and true or false
end

function M.leads(character, spec)
    if not M.group_win(character, spec.group) then return false end
    if spec.event ~= 0 then return true end
    local wins = read([[
        SELECT COUNT(DISTINCT event_id) FROM underfoot_brell_raid_victories
        WHERE character_id=? AND event_id IN (304131001,304131002,304131003)
    ]], {character})
    return wins and tonumber(wins[1]) == 3
end

function M.dz_matches(dz, spec)
    return dz and dz.valid and dz:GetName()==spec.name and dz:GetZoneID()==spec.zone
        and dz:GetZoneVersion()==spec.version and dz:GetInstanceID()>0
end

local function request(client, spec)
    local raid = client:GetRaid()
    if not raid.valid or not raid:IsLeader(client) then
        client:Message(13, "Only your raid leader can request this expedition.")
        return
    end
    if not M.leads(client:CharacterID(), spec) then
        client:Message(13, "You have not earned the victories required to request this expedition.")
        return
    end
    if client:GetExpedition().valid then
        client:Message(13, "You already belong to an expedition.")
        return
    end
    local roster = read("SELECT COUNT(*) FROM raid_members WHERE raidid=? AND charid>0", {raid:GetID()})
    local size = roster and tonumber(roster[1]) or 0
    if size < M.minimum or size > M.maximum then
        client:Message(13, "Form a raid of 6 to 54 characters.")
        return
    end

    local locks = read([[
        SELECT COUNT(*) FROM raid_members r
        JOIN underfoot_brell_raid_victories v ON v.character_id=r.charid
        JOIN underfoot_brell_raid_events e ON e.dz_uuid=v.dz_uuid AND e.template_id=v.template_id
          AND e.instance_id=v.instance_id AND e.event_id=v.event_id
        WHERE r.raidid=? AND v.event_id=? AND e.won_at+?>UNIX_TIMESTAMP()
    ]], {raid:GetID(), spec.event, M.lockout})
    if not locks or tonumber(locks[1]) ~= 0 then
        client:Message(13, "This raid has an active victory lockout or the expedition is unavailable.")
        return
    end
    client:CreateExpeditionFromTemplate(spec.template)
end

function M.public_say(e, key)
    local spec, client = data[key], e.other
    if not client or not client.valid or not route.public(e.self, spec.zone, spec.contact, spec.placement) then
        return false
    end
    local phrase = route.words(e)
    local assigned = M.dz_matches(client:GetExpedition(), spec)
    if phrase == spec.request or phrase == "i " .. spec.request or
        (key == "masked" and phrase == "we will face them") then
        request(client, spec)
        return true
    end
    if phrase == "enter raid" or (assigned and (phrase == spec.enter or phrase == "i am " .. spec.enter)
        and not client:IsTaskActive(spec.group)) then
        if not assigned then
            client:Message(13, "You are not assigned to this raid expedition.")
        elseif not M.attends(client:CharacterID(), spec) then
            client:Message(13, "Loot and use a Coin of Brell before entering this expedition.")
        else
            client:MovePCDynamicZone(spec.zone, spec.version, false)
        end
        return true
    end
    if phrase == "hail" or phrase:match("^hail,") then
        client:Message(15, spec.name .. ": " .. eq.say_link(assigned and "enter raid" or spec.request))
    end
    return false
end

return M
