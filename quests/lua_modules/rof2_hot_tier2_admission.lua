local progression=require("rof2_por_progression")
local runtime=require("rof2_dodh_raid_runtime")
local base=require("rof2_hot_raid_admission")
local read=require("rof2_dodh_scene_receipts").read_one

local M={}
local group_sql=[[SELECT 1 FROM completed_shared_tasks t JOIN completed_shared_task_members m
    ON m.shared_task_id=t.id WHERE m.character_id=? AND t.task_id=?
    AND t.completion_time>=t.accepted_time LIMIT 1]]
local prior_sql=[[SELECT COUNT(DISTINCT event_id) FROM hot_tier1_raid_victories
    WHERE character_id=? AND event_id IN (304136001,304136002)]]

function M.attends(c,r)
    if not c or not c.valid or c:GetGM() or not read(group_sql,{c:CharacterID(),r.group}) then return false end
    local char=c:CharacterID()
    local prior=read(prior_sql,{char})
    if not prior or tonumber(prior[1])~=2 then return false end
    if r.upper then
        local wins=read([[SELECT COUNT(DISTINCT event_id) FROM hot_tier2_raid_victories
            WHERE character_id=? AND event_id BETWEEN 304137001 AND 304137004]],{char})
        return wins and tonumber(wins[1])==4 and
            not not read("SELECT 1 FROM hot_tier2_rusty_gate_flags WHERE character_id=?",{char})
    end
    return true
end

local function leads(c,r)
    if not M.attends(c,r) then return false end
    local char=c:CharacterID()
    for _,task in ipairs(r.personal) do
        if not read([[SELECT 1 FROM completed_tasks WHERE charid=? AND taskid=?
            AND activityid=-1 AND completedtime>0 LIMIT 1]],{char,task}) then return false end
    end
    for _,task in ipairs(r.shared or {}) do
        if not read(group_sql,{char,task}) then return false end
    end
    return true
end

function M.contact(e,r)
    local c=e.other
    if not c or not c.valid or not progression.public(e.self,r.contact_zone,r.contact,r.contact_spawn) then return false end
    local phrase=progression.words(e)
    if phrase=="take the expedition" then
        local dz=c:GetExpedition()
        if M.attends(c,r) and dz.valid and dz:GetName()==r.name and dz:GetZoneID()==r.zone
            and dz:GetZoneVersion()==r.version and dz:GetInstanceID()>0 then
            c:MovePCDynamicZone(r.zone,r.version,false)
        else
            c:Message(13,"You need the required personal progression and an assignment to this expedition.")
        end
        return true
    end
    if phrase=="request the expedition" then
        local raid=c:GetRaid()
        if c:GetExpedition().valid or not raid.valid or not raid:IsLeader(c) or not leads(c,r) then
            c:Message(13,r.upper and "The leader needs Redemption, the local requests, all four victories and a redeemed Rusty Gate Key."
                or "The raid leader needs the local requests, group mission and both first-tier victories.")
            return true
        end
        local row=read("SELECT COUNT(DISTINCT charid) FROM raid_members WHERE raidid=? AND charid>0",{raid:GetID()})
        local count=row and tonumber(row[1]) or 0
        if count<3 or count>54 then
            c:Message(13,"Form a raid of three to fifty-four members.")
        else
            c:CreateExpeditionFromTemplate(r.template)
        end
        return true
    end
    if phrase=="hail" and not r.legacy_hail then
        e.self:Say("Say request the expedition to organize a raid or take the expedition to join it.")
        return true
    end
    return false
end

function M.scope(c,r)
    if M.attends(c,r) then return runtime.scope(c,r) end
end

M.return_to_contact=base.return_to_contact
return M
