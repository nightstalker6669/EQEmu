local progression=require("rof2_por_progression")
local runtime=require("rof2_dodh_raid_runtime")
local earlier=require("rof2_hot_tier2_admission")
local read=require("rof2_dodh_scene_receipts").read_one

local M={}
local group_sql=[[SELECT 1 FROM completed_shared_tasks t
    JOIN completed_shared_task_members m ON m.shared_task_id=t.id
    WHERE m.character_id=? AND t.task_id=? AND t.completion_time>=t.accepted_time LIMIT 1]]
local all_group_sql=[[SELECT COUNT(DISTINCT t.task_id) FROM completed_shared_tasks t
    JOIN completed_shared_task_members m ON m.shared_task_id=t.id
    WHERE m.character_id=? AND t.task_id BETWEEN 920380 AND 920389
      AND t.completion_time>=t.accepted_time]]
local progress_sql=[[SELECT COUNT(DISTINCT v.event_id) FROM hot_late_raid_victories v
    WHERE v.character_id=? AND v.event_id BETWEEN 304138001 AND ?]]
local key_sql="SELECT 1 FROM hot_late_gate_flags WHERE character_id=? AND key_item=?"

function M.attends(c,route)
    if not c or not c.valid or c:GetGM() then return false end
    local id=c:CharacterID()
    if route.group==0 then
        local group=read(all_group_sql,{id})
        if not group or tonumber(group[1])~=10 then return false end
    elseif not read(group_sql,{id,route.group}) then
        return false
    end
    local prior=read([[SELECT
        (SELECT COUNT(DISTINCT event_id) FROM hot_tier1_raid_victories
            WHERE character_id=? AND event_id BETWEEN 304136001 AND 304136002),
        (SELECT COUNT(DISTINCT event_id) FROM hot_tier2_raid_victories
            WHERE character_id=? AND event_id BETWEEN 304137001 AND 304137004),
        (SELECT COUNT(*) FROM hot_tier2_rusty_gate_flags WHERE character_id=?)]],{id,id,id})
    if not prior or tonumber(prior[1])~=2 or tonumber(prior[2])~=4 or tonumber(prior[3])~=1 then
        return false
    end
    if route.gate>0 then
        local wins=read(progress_sql,{id,304138002+route.gate})
        if not wins or tonumber(wins[1])~=route.gate+2 or not read(key_sql,{id,56723}) then
            return false
        end
    end
    return route.gate~=3 or not not read(key_sql,{id,56725})
end

local function leads(c,route)
    if not M.attends(c,route) then return false end
    local id=c:CharacterID()
    for _,task in ipairs(route.personal) do
        local task_win=read([[SELECT 1 FROM completed_tasks WHERE charid=? AND taskid=?
            AND activityid=-1 AND completedtime>0 LIMIT 1]],{id,task})
        if not task_win then return false end
    end
    for _,task in ipairs(route.shared) do
        if not read(group_sql,{id,task}) then return false end
    end
    return true
end

function M.contact(e,route)
    local c=e.other
    if not c or not c.valid or not progression.public(e.self,route.zone,route.contact,route.contact_spawn) then
        return false
    end
    local phrase=progression.words(e)
    if phrase=="take the expedition" then
        local dz=c:GetExpedition()
        if M.attends(c,route) and dz.valid and dz:GetName()==route.name and dz:GetZoneID()==route.zone
            and dz:GetZoneVersion()==route.version and dz:GetInstanceID()>0 then
            c:MovePCDynamicZone(route.zone,route.version,false)
        else
            c:Message(13,"You need the required personal wins, redeemed keys and assignment to this expedition.")
        end
        return true
    end
    if phrase=="request the expedition" then
        local raid=c:GetRaid()
        if c:GetExpedition().valid or not raid.valid or not raid:IsLeader(c) or not leads(c,route) then
            c:Message(13,"The raid leader needs their own required missions, raid victories and redeemed keys.")
            return true
        end
        local row=read("SELECT COUNT(DISTINCT charid) FROM raid_members WHERE raidid=? AND charid>0",{raid:GetID()})
        local count=row and tonumber(row[1]) or 0
        if count<3 or count>54 then
            c:Message(13,"Form a raid of three to fifty-four members.")
        else
            c:CreateExpeditionFromTemplate(route.template)
        end
        return true
    end
    if phrase=="hail" and not route.legacy_hail then
        e.self:Say("Say request the expedition to organize a raid or take the expedition to join it.")
        return true
    end
    return false
end

function M.scope(c,route)
    if M.attends(c,route) then return runtime.scope(c,route) end
end

M.return_to_contact=earlier.return_to_contact
return M
