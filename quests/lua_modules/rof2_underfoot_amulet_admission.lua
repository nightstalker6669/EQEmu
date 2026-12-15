local data = require("rof2_underfoot_amulet_data")
local read = require("rof2_dodh_scene_receipts").read_one
local scope = require("rof2_por_progression")
local M = {lockout = 5 * 86400}

local function count(query, ...)
    local row = read(query, {...})
    return row and tonumber(row[1])
end

local coin_wins = [[SELECT COUNT(DISTINCT event_id) FROM underfoot_brell_raid_victories
                    WHERE character_id=? AND event_id IN (304131001,304131002,304131003)]]
local emblem_wins = [[SELECT COUNT(DISTINCT event_id) FROM underfoot_emblem_raid_victories
                      WHERE character_id=? AND event_id IN (304132001,304132002,304132003,304132004)]]
local amulet_wins = [[SELECT COUNT(DISTINCT event_id) FROM underfoot_amulet_raid_victories
                      WHERE character_id=? AND event_id IN (304133001,304133002,304133003,304133004)]]

function M.attends(id, route)
    if route.key ~= "audience" then
        return not not read("SELECT 1 FROM underfoot_brell_emblem_flags WHERE character_id=?", {id})
    end
    return read("SELECT 1 FROM underfoot_brell_amulet_flags WHERE character_id=?", {id})
        and count([[SELECT COUNT(DISTINCT event_id) FROM underfoot_amulet_raid_victories
                    WHERE character_id=? AND template_id=921218 AND event_id IN (304133003,304133004)]], id) == 2
end

function M.leads(id, route)
    return M.attends(id, route)
        and read([[SELECT 1 FROM underfoot_tier8_attendance a
            JOIN completed_shared_tasks t ON t.id=a.shared_task_id AND t.task_id=a.task_id
            JOIN completed_shared_task_members m ON m.shared_task_id=t.id AND m.character_id=a.character_id
            WHERE a.character_id=? AND a.task_id=? AND t.completion_time>0 LIMIT 1]], {id,route.group})
        and count(coin_wins, id) == 3 and count(emblem_wins, id) == 4
        and (route.key ~= "audience" or count(amulet_wins, id) == 4)
end

function M.active_event(dz, event)
    local active = count([[SELECT COUNT(*) FROM dynamic_zone_members m
        JOIN underfoot_amulet_raid_victories v ON v.character_id=m.character_id
        JOIN underfoot_amulet_raid_events e USING(dz_uuid,template_id,event_id,instance_id)
        WHERE m.dynamic_zone_id=? AND v.event_id=? AND e.won_at+?>UNIX_TIMESTAMP()]],
        dz:GetID(), event, M.lockout)
    return active ~= 0
end

local function request(client, route)
    local raid=client:GetRaid()
    if not raid.valid or not raid:IsLeader(client) or client:GetExpedition().valid
        or not M.leads(client:CharacterID(), route) then
        client:Message(13, "The raid leader needs the required completed mission, wins and key.")
        return
    end
    local size = count("SELECT COUNT(*) FROM raid_members WHERE raidid=? AND charid>0",raid:GetID()) or 0
    if size<6 or size>54 then client:Message(13,"Form a raid of 6 to 54 members."); return end
    if route.key == "fungal" or route.key == "cunning" then
        local active = count([[SELECT COUNT(*) FROM raid_members m
            JOIN underfoot_amulet_raid_victories v ON v.character_id=m.charid
            JOIN underfoot_amulet_raid_events e USING(dz_uuid,template_id,event_id,instance_id)
            WHERE m.raidid=? AND v.template_id=? AND e.won_at+?>UNIX_TIMESTAMP()]],
            raid:GetID(),route.template,M.lockout)
        if active ~= 0 then client:Message(13,"An active victory lockout prevents this expedition."); return end
    end
    client:CreateExpeditionFromTemplate(route.template)
end

local function assigned(dz, route)
    return dz.valid and dz:GetName() == route.name and dz:GetZoneID() == route.zone
        and dz:GetZoneVersion() == route.version and dz:GetInstanceID() > 0
end

function M.say(e, key)
    local route,c = data.routes[key],e.other
    if not c or not c.valid or not scope.public(e.self,route.zone,route.contact,route.contact_spawn) then return false end
    local words = scope.words(e)
    if words == route.enter or (key ~= "audience" and key ~= "trials" and words == "enter raid") then
        if not assigned(c:GetExpedition(),route) then
            c:Message(13,"You are not assigned to this expedition.")
        elseif not M.attends(c:CharacterID(),route) then
            c:Message(13,key=="audience" and "Use an Amulet of Brell and complete both Trials." or "Loot and use an Emblem of Brell first.")
        else
            c:MovePCDynamicZone(route.zone,route.version,false)
        end
        return true
    end
    if words == route.request then
        if key=="fungal" and assigned(c:GetExpedition(),route) then
            c:Message(15,"You may enter when "..eq.say_link(route.enter)..".")
        else
            request(c,route)
        end
        return true
    end
    return false
end

return M
