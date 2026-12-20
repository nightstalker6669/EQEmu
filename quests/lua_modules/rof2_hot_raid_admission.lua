local progression = require("rof2_por_progression")
local runtime = require("rof2_dodh_raid_runtime")
local read = require("rof2_dodh_scene_receipts").read_one

local M = {}
local group_sql = [[SELECT 1 FROM completed_shared_tasks t
    JOIN completed_shared_task_members m ON m.shared_task_id=t.id
    WHERE m.character_id=? AND t.task_id=?
      AND t.completion_time>=t.accepted_time LIMIT 1]]
local personal_sql = [[SELECT 1 FROM completed_tasks
    WHERE charid=? AND taskid=? AND activityid=-1 AND completedtime>0 LIMIT 1]]

function M.attends(c, route)
    if not c or not c.valid or c:GetGM() or not read(group_sql,{c:CharacterID(),route.group}) then
        return false
    end
    if route.tier_two then
        local wins=read([[SELECT COUNT(DISTINCT event_id) FROM hot_tier1_raid_victories
            WHERE character_id=? AND event_id IN (304136001,304136002)]],{c:CharacterID()})
        return wins and tonumber(wins[1])==2
    end
    return true
end

local function leads(c, route)
    if not M.attends(c,route) then return false end
    for _,task in ipairs(route.personal) do
        if not read(personal_sql,{c:CharacterID(),task}) then return false end
    end
    return true
end

function M.contact(e,route)
    local c=e.other
    if not c or not c.valid or not progression.public(e.self,route.contact_zone,route.contact,route.contact_spawn) then
        return false
    end
    local phrase=progression.words(e)
    if phrase=="take the expedition" then
        local dz=c:GetExpedition()
        if M.attends(c,route) and dz.valid and dz:GetName()==route.name and dz:GetZoneID()==route.zone
            and dz:GetZoneVersion()==route.version and dz:GetInstanceID()>0 then
            c:MovePCDynamicZone(route.zone,route.version,false)
        else
            c:Message(13,"You need your own progression and an assignment to this expedition.")
        end
        return true
    end
    if phrase=="request the expedition" then
        local raid=c:GetRaid()
        if c:GetExpedition().valid or not raid.valid or not raid:IsLeader(c) or not leads(c,route) then
            c:Message(13,"The raid leader must have finished the local requests and earned the required victories.")
            return true
        end
        local row=read("SELECT COUNT(DISTINCT charid) FROM raid_members WHERE raidid=? AND charid>0",{raid:GetID()})
        local count=row and tonumber(row[1]) or 0
        if count<3 or count>54 then
            c:Message(13,"This expedition requires a raid of three to fifty-four assigned characters.")
        else
            c:CreateExpeditionFromTemplate(route.template)
        end
        return true
    end
    if phrase=="hail" then
        e.self:Say("Say request the expedition to organize a raid, or take the expedition to join your assignment.")
        return true
    end
    return false
end

function M.return_to_contact(c,route)
    local dst=route.return_point
    c:MovePCInstance(route.contact_zone,0,dst[1],dst[2],dst[3],dst[4])
end

function M.scope(c,route)
    if M.attends(c,route) then return runtime.scope(c,route) end
end

return M
