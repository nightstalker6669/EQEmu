local M = {}

local fun, mess, fruit, cure, fear, heart = 3040520, 3040521, 3040522, 3040523, 3040524, 3040525
local requests = {
    [758027] = {zone=758, spawn=153776, task=fun, phrase="seeds",
        offer="The fungus beds respond differently on each side of the path. Ask me about the seeds to help with a survey.",
        work="Quiet the saplings outdoors and inspect both marked beds before reporting back."},
    [758052] = {zone=758, spawn=153911, task=mess, phrase="help",
        offer="The ants have scattered the path markers. I need help clearing the branch beside this platform.",
        work="Check the damaged branch and clear the ants nearby. Then tell me what you found."},
    [758061] = {zone=758, spawn=154004, task=fruit, phrase="hail",
        offer="I need another pair of eyes on the canopy. Check the fruit bough and drive off the creatures feeding there.",
        work="Inspect the bough, clear the feeding frogs, and bring me your report."},
}

local function earned(client, task)
    for prior = fun, math.min(task - 1, cure) do
        if not client:IsTaskCompleted(prior) then
            return false
        end
    end
    if task >= fear and not client:HasCompletedAchievement(2075820) then
        return false
    end
    return task ~= heart or client:IsTaskCompleted(fear)
end

local function is_public(e, zone, spawn)
    return e.other and e.other.valid and eq.get_zone_id() == zone and
        eq.get_zone_instance_version() == 0 and eq.get_zone_instance_id() == 0 and
        e.self:GetSpawnPointID() == spawn
end

function M.partisan(e, npc)
    local request = requests[npc]
    if not request or not is_public(e, request.zone, request.spawn) then
        return
    end
    local message = tostring(e.message or ""):lower()
    local hail = message:match("^hail")
    if message == request.phrase or (hail and request.phrase == "hail") then
        if e.other:IsTaskActive(request.task) then
            e.self:Say(request.work)
        elseif earned(e.other, request.task) then
            e.self:Say(request.offer)
            eq.task_selector({request.task})
        else
            e.self:Say("Finish the earlier Evantil fieldwork before helping me here.")
        end
    elseif hail and not e.other:IsTaskActive(request.task) then
        e.self:Say(request.offer)
    end
end

local yioan_requests = {help=cure, test=fear, assist=heart}
local yioan_entries = {know={task=fear, version=21}, ready={task=heart, version=22}}

function M.yioan(e)
    if not is_public(e, 728, 304102441) then
        return
    end
    local message = tostring(e.message or ""):lower()
    local client = e.other
    local request = yioan_requests[message]
    local entry = yioan_entries[message]
    if request and not client:IsTaskActive(request) then
        if earned(client, request) then
            eq.task_selector({request})
        else
            e.self:Say("Bring the earlier Evantil reports before we move on.")
        end
    elseif entry and client:IsTaskActive(entry.task) then
        if client:GetSharedTaskInstanceID(entry.task, 758, entry.version) ~= 0 then
            client:MovePCDynamicZone(758, entry.version)
        else
            e.self:Say("You need an active passage for your own group.")
        end
    elseif message:match("^hail") then
        if client:IsTaskActive(heart) then
            e.self:Say("Say ready when your group can enter the ant grounds.")
        elseif client:IsTaskActive(fear) then
            e.self:Say("Say know when your group can enter the root hollow.")
        elseif client:IsTaskActive(cure) then
            e.self:Say("Check the feeding site in the upper tree, clear the wretched hunters, and tell me what you saw.")
        else
            e.self:Say("Say help for the study, test for the root hollow, or assist for the ant grounds.")
        end
    end
end

function M.guide(e, task, version, spawn, instructions)
    local client = e.other
    local instance = eq.get_zone_instance_id()
    if not client or not client.valid or eq.get_zone_id() ~= 758 or
        eq.get_zone_instance_version() ~= version or instance == 0 or e.self:GetSpawnPointID() ~= spawn then
        return
    end

    local message = tostring(e.message or ""):lower()
    if message == "leave" then
        client:MovePC(728, 2765, -600, 9.7762, 345)
    elseif message:match("^hail") then
        if client:IsTaskActivityActive(task, 0) and client:GetSharedTaskInstanceID(task, 758, version) == instance then
            e.self:Say(instructions)
        elseif client:IsTaskActivityActive(task, 5) or client:IsTaskActivityActive(task, 6) then
            e.self:Say("The way is clear. Open the field cache and say leave when you're done.")
        else
            e.self:Say("Say leave to return to Beasts' Domain.")
        end
    end
end

return M
