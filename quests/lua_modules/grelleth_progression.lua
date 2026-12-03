local M = {}

local zone = 759
local first, kotul, queen = 3040526, 3040532, 3040533
local partisan = 2075920
local public = {
    {word="information", task=first, work="Walk the marked outlook and report what the scouts are doing."},
    {word="scouts", task=first+1, work="Speak with Ain, then clear the scouts near the old track."},
    {word="defenses", task=first+2, work="Meet Relco and break up the handlers and their beasts."},
    {word="access", task=first+3, work="Ask Jaris about the perimeter, then look for the priests maintaining it."},
    {word="forces", task=first+4, work="See Sherri before making a sweep of the forward guards."},
    {word="clues", task=first+5, work="Inspect the supply path and bring your findings to Ain before you report back."},
}
local missions = {
    [kotul] = {word="strike force", version=21, guide=759980, spawn=304104040,
        briefing="Clear the transport watch. Search the abandoned loading ground and defeat the officer guarding the operation."},
    [queen] = {word="organized assault", version=22, guide=759986, spawn=304104046,
        briefing="Break the court's outlying watch, inspect the signal rise, and confront the commander beyond it."},
}
local support = {
    [759013]={task=first+2, spawn=154159, line="Take out the handlers and their beasts before they can regroup."},
    [759010]={task=first+3, spawn=154156, line="Follow the ground marks near the perimeter and see which priests are tending them."},
    [759001]={task=first+4, spawn=154147, line="The patrols forward of the camp are your first concern. Come back with a clear count."},
}

local function message(e)
    return tostring(e.message or ""):lower():match("^%s*(.-)%s*[!?.]*%s*$")
end

local function valid(e, version, spawn)
    return e.other and e.other.valid and eq.get_zone_id() == zone and
        eq.get_zone_instance_version() == version and e.self:GetSpawnPointID() == spawn
end

local function earned(client, task)
    for prior = first, task - 1 do
        if not client:IsTaskCompleted(prior) then
            return false
        end
    end
    return task < kotul or client:HasCompletedAchievement(partisan)
end

local function offer(e, task)
    local client = e.other
    if not client:IsTaskActive(task) and earned(client, task) then
        eq.task_selector({task})
    elseif client:IsTaskActive(task) then
        e.self:Say("Your group is already on this assignment.")
    else
        e.self:Say("Finish the earlier assignments before asking for this one.")
    end
end

local function link(word)
    return eq.say_link(word, false, word)
end

function M.reena(e)
    if not valid(e, 0, 154154) or eq.get_zone_instance_id() ~= 0 then
        return
    end
    local words = message(e)
    for _, assignment in ipairs(public) do
        if words == assignment.word then
            offer(e, assignment.task)
            return
        end
    end
    if words == "plan" or words:match("^hail") then
        for _, assignment in ipairs(public) do
            if e.other:IsTaskActive(assignment.task) then
                e.self:Say(assignment.work)
                return
            end
            if not e.other:IsTaskCompleted(assignment.task) then
                e.self:Say("Ask me about " .. link(assignment.word) .. " for your next assignment.")
                return
            end
        end
        e.self:Say("Ain has the next operation. Speak with him when your party is ready.")
    end
end

function M.ain(e)
    if not valid(e, 0, 154153) or eq.get_zone_instance_id() ~= 0 then
        return
    end
    local words, client = message(e), e.other
    if words == missions[kotul].word or words == "i have a strike force" then
        offer(e, kotul)
    elseif words == missions[queen].word or words == "let's do an organized assault" then
        offer(e, queen)
    elseif words == "ready" then
        for _, task in ipairs({kotul, queen}) do
            local version = missions[task].version
            if client:IsTaskActive(task) and client:GetSharedTaskInstanceID(task, zone, version) ~= 0 then
                client:MovePCDynamicZone(zone, version)
                return
            end
        end
        e.self:Say("I can send you only to your own active assignment.")
    elseif words:match("^hail") then
        if client:IsTaskActive(kotul) or client:IsTaskActive(queen) then
            e.self:Say("Tell me when you are " .. link("ready") .. " to enter.")
        elseif client:IsTaskActive(first+1) then
            e.self:Say("The scouts have been moving along the old track. Clear it, then report to Reena.")
        elseif client:IsTaskActive(first+5) then
            e.self:Say("I will compare your survey with our patrol records. Report back to Reena.")
        elseif not earned(client, kotul) then
            e.self:Say("Reena can put you to work. I need her full report first.")
        elseif earned(client, queen) then
            e.self:Say("Ask for a " .. link("strike force") .. " or an " .. link("organized assault") .. ".")
        else
            e.self:Say("Ask for a " .. link("strike force") .. " when your group is assembled.")
        end
    end
end

function M.support(e, npc)
    local row = support[npc]
    if row and valid(e, 0, row.spawn) and eq.get_zone_instance_id() == 0 and
        e.other:IsTaskActivityActive(row.task, 0) and message(e):match("^hail") then
        e.self:Say(row.line)
    end
end

function M.guide(e, task)
    local row = missions[task]
    local instance = eq.get_zone_instance_id()
    if not row or not valid(e, row.version, row.spawn) or instance == 0 then
        return
    end
    local words, client = message(e), e.other
    if words == "leave" then
        client:MovePC(zone, 278, 1180, -2.9626, 128)
    elseif words:match("^hail") then
        if client:IsTaskActivityActive(task, 0) and client:GetSharedTaskInstanceID(task, zone, row.version) == instance then
            e.self:Say(row.briefing)
        elseif client:IsTaskActivityActive(task, 6) or client:IsTaskActivityActive(task, 7) then
            e.self:Say("The cache is clear. Open it before returning.")
        else
            e.self:Say("Say " .. link("leave") .. " when you need to return to camp.")
        end
    end
end

return M
