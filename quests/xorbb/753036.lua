local rivervale = 3040493
local return_mission = 3040494

local function can_request_rivervale(client)
    if not client:HasCompletedAchievement(2075325) then
        return false
    end
    for task = 3040474, 3040476 do
        if not client:IsTaskCompleted(task) then
            return false
        end
    end
    return true
end

local function rivervale_say(e)
    local client = e.other
    if not client or not client.valid or eq.get_zone_id() ~= 753 or
        eq.get_zone_instance_version() ~= 0 or eq.get_zone_instance_id() ~= 0 or
        e.self:GetSpawnPointID() ~= 155845 then
        return
    end

    local message = tostring(e.message or ''):lower()
    local active = client:IsTaskActive(rivervale)
    if message == "battle" and not active then
        if can_request_rivervale(client) then
            eq.task_selector({rivervale})
        else
            e.self:Say("Finish the work for Brantun and Barleyburr first. I need someone who knows those trails.")
        end
    elseif message == "go" and active then
        if client:GetSharedTaskInstanceID(rivervale, 753, 21) ~= 0 then
            client:MovePCDynamicZone(753, 21)
        else
            e.self:Say("Your group's passage is unavailable. Check that your mission is still active.")
        end
    elseif message:match("^hail") then
        if active then
            e.self:Say("The courier is waiting. Say " .. eq.say_link("go", false, "go") .. " to meet her.")
        elseif can_request_rivervale(client) then
            e.self:Say("Rivervale needs the warning carried quietly. Ask me about the " ..
                eq.say_link("battle", false, "battle") .. " when your group is ready.")
        end
    end
end

local function return_say(e)
    local client = e.other
    if not client or not client.valid or eq.get_zone_id() ~= 753 or
        eq.get_zone_instance_version() ~= 0 or eq.get_zone_instance_id() ~= 0 or
        e.self:GetSpawnPointID() ~= 155845 then
        return
    end

    local message = tostring(e.message or ''):lower()
    local active = client:IsTaskActive(return_mission)
    local earned = can_request_rivervale(client) and client:IsTaskCompleted(rivervale)
    if message == "small" and not active then
        if earned then
            eq.task_selector({return_mission})
        else
            e.self:Say("Bring me word from the Rivervale courier first. The work for Brantun and Barleyburr must also be done.")
        end
    elseif message == "enter" and active then
        if client:GetSharedTaskInstanceID(return_mission, 753, 22) ~= 0 then
            client:MovePCDynamicZone(753, 22)
        else
            e.self:Say("Your group has no passage to the watch post.")
        end
    elseif message:match("^hail") then
        if active then
            e.self:Say("Say " .. eq.say_link("enter", false, "enter") .. " to reach the watch post.")
        elseif earned then
            e.self:Say("A " .. eq.say_link("small", false, "small") .. " party can get past the sentries along the ridge.")
        end
    end
end

-- Compose only with a reviewed predecessor; unknown callbacks need a merge.
local previous_say=event_say
function event_say(e)
    if require("rof_tier_two_raid_admission").say(e, "xorbb") then return end

 local old
 if previous_say then old=previous_say(e)end
 require('achievement_quest_xorbb').say(e)
 rivervale_say(e)
 return_say(e)
 return old
end

local previous_accepted=event_task_accepted
function event_task_accepted(e)
 local old
 if previous_accepted then old=previous_accepted(e)end
 require('achievement_quest_xorbb').accepted(e)
 return old
end
