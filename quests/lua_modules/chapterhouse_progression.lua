local M = {}

local zone, robe, disguise = 760, 70629, 37615
local infiltrating, operation, dead_gnomes = 3040534, 3040538, 3040539
local run, matter = 3040540, 3040541
local partisan = 2076020

local contacts = {
    [760079] = 152716, [760109] = 152810,
    [760100] = 152794, [760104] = 152799, [760101] = 152795,
    [760018] = 152481, [760021] = 152489, [760122] = 152856,
    [760117] = 152845, [760003] = 152452,
}

local children = {
    [760100] = {task = 3040535, parent_step = 1, finish = 2,
        assignment = "Walk the lower inspection bay and clear out the experiments that slipped their pens.",
        report = "I'll mark the bay safe on the shift record. Tell Plinki she can use the passage again."},
    [760104] = {task = 3040536, parent_step = 2, finish = 3,
        assignment = "The storage aisle is in disorder. Clear out the loose experiments and check the rack behind them.",
        report = "That's one aisle I can open again. Orson still has work in the far gallery."},
    [760101] = {task = 3040537, parent_step = 3, finish = 3, word = "take care",
        assignment = "Take a count in the far gallery and clear the failed experiments before they reach the worktables.",
        report = "I'll close the gallery for the night. Your shift with us is done."},
}

local missions = {
    [run] = {version = 21, spawn = 304104140, request = "help", enter = "enter",
        briefing = "The east watch is holding the road. Break their lines, then cross the muster ground and signal me once the captain falls."},
    [matter] = {version = 22, spawn = 304104146, request = "group", enter = "go",
        briefing = "Clear the ward stations around the west court, then inspect the stripped altar. Confront its keeper and report before you open the stores."},
}

local function words(e)
    return tostring(e.message or ""):lower():match("^%s*(.-)%s*[!?.]*%s*$")
end

local function link(word)
    return eq.say_link(word, false, word)
end

local function matches(e, version, spawn)
    return e.other and e.other.valid and eq.get_zone_id() == zone and
        eq.get_zone_instance_version() == version and e.self:GetSpawnPointID() == spawn
end

local function public(e, npc)
    return matches(e, 0, contacts[npc]) and eq.get_zone_instance_id() == 0
end

local function disguised(e)
    if e.other:FindBuff(disguise) then
        return true
    end
    e.self:Say("I don't recognize you as one of the Burning Dead. Move along.")
    return false
end

local function grant_robes(e)
    local client = e.other
    if client:GetInventory():HasItem(robe, 1, 255) >= 0 or client:HasItemOnCorpse(robe) then
        e.self:Say("Your robes are already in your keeping. Use the robe's click effect before you speak to the Burning Dead.")
        return
    end
    client:SummonItem(robe)
    e.self:Say("Put on the disguise with the robe's click effect. Keep it ready if they question you again.")
end

function M.accepted(e)
    if e.task_id == infiltrating and public(e, 760079) and e.other:IsTaskActive(infiltrating) then
        grant_robes(e)
    end
end

local function birton(e, phrase)
    local client = e.other
    local active = client:IsTaskActive(infiltrating)
    if (phrase == "need more robes" or phrase == "more robes") and (active or
        (client:IsTaskCompleted(infiltrating) and not client:IsTaskCompleted(dead_gnomes))) then
        grant_robes(e)
    elseif phrase == "infiltrate" and not active and not client:IsTaskCompleted(infiltrating) then
        eq.task_selector({infiltrating})
    elseif phrase:match("^hail") then
        if client:IsTaskActivityActive(infiltrating, 4) then
            client:UpdateTaskActivity(infiltrating, 4, 1)
            e.self:Say("Three verified reports. Now we know who keeps the lower halls running.")
        elseif active or (client:IsTaskCompleted(infiltrating) and not client:IsTaskCompleted(dead_gnomes)) then
            e.self:Say("If you lost your disguise, tell me you " .. link("need more robes") .. ".")
        elseif not client:IsTaskCompleted(infiltrating) then
            e.self:Say("Can you " .. link("infiltrate") .. " their work crews and find out how the lower halls operate?")
        end
    end
end

local function child(e, phrase, row)
    local client = e.other
    if not client:IsTaskActivityActive(infiltrating, row.parent_step) then
        return
    end
    if not disguised(e) then
        return
    end
    if client:IsTaskActivityActive(row.task, row.finish) then
        client:UpdateTaskActivity(row.task, row.finish, 1)
        e.self:Say(row.report)
    end
    if client:IsTaskCompleted(row.task) then
        client:UpdateTaskActivity(infiltrating, row.parent_step, 1)
    elseif client:IsTaskActive(row.task) then
        e.self:Say(row.assignment)
    elseif not row.word or row.word == phrase then
        eq.task_selector({row.task})
    else
        e.self:Say("Can you " .. link(row.word) .. " of the trouble in the gallery?")
    end
end

local function follow_up(e, phrase, task, previous, request, alternate)
    local client = e.other
    if client:IsTaskCompleted(task) then
        return
    end
    if not client:IsTaskCompleted(previous) then
        e.self:Say("Get your last shift signed off before asking for more work.")
        return
    end
    if not disguised(e) then
        return
    end
    if client:IsTaskActivityActive(task, 0) then
        client:UpdateTaskActivity(task, 0, 1)
    elseif client:IsTaskActive(task) then
        e.self:Say("You have a job already. Follow what's recorded in your journal.")
    elseif phrase == request or phrase == alternate then
        eq.task_selector({task})
    else
        e.self:Say("We have work if you are ready. Say " .. link(request) .. " when you want the details.")
    end
end

local function ioris(e, phrase)
    local client = e.other
    for _, task in ipairs({run, matter}) do
        local row = missions[task]
        if phrase == row.enter then
            if client:IsTaskActive(task) and client:GetSharedTaskInstanceID(task, zone, row.version) ~= 0 then
                client:MovePCDynamicZone(zone, row.version)
            else
                e.self:Say("I can only send you into an assignment your group actually holds.")
            end
            return
        end
        if phrase == row.request or phrase == "i will help" and task == run or
            phrase == "i have a group" and task == matter then
            if not client:HasCompletedAchievement(partisan) or
                (task == matter and not client:IsTaskCompleted(run)) then
                e.self:Say("I need your finished Chapterhouse assignments before I can send your group in.")
            elseif not client:IsTaskActive(task) then
                eq.task_selector({task})
            end
            return
        end
    end
    if phrase:match("^hail") then
        if client:IsTaskActive(run) then
            e.self:Say("Say " .. link("enter") .. " when you're ready for the east watch.")
        elseif client:IsTaskActive(matter) then
            e.self:Say("Say " .. link("go") .. " when you're ready for the west court.")
        elseif client:HasCompletedAchievement(partisan) then
            e.self:Say("Ask if you can " .. link("help") .. " at the east watch. After that, tell me you have a " ..
                link("group") .. " for the west court.")
        else
            e.self:Say("Bring me the complete report from Sir Birton's operation before we talk about a strike.")
        end
    end
end

function M.contact(e, npc)
    if not public(e, npc) then
        return
    end
    local phrase, client = words(e), e.other
    if npc == 760079 then
        birton(e, phrase)
    elseif npc == 760003 then
        ioris(e, phrase)
    elseif npc == 760018 and (phrase:match("^hail") or phrase == "willing" or phrase == "prove her wrong") then
        follow_up(e, phrase, operation, infiltrating, "willing", "prove her wrong")
    elseif npc == 760122 and (phrase:match("^hail") or phrase == "find") then
        follow_up(e, phrase, dead_gnomes, operation, "find")
    elseif (phrase:match("^hail") or (children[npc] and phrase == children[npc].word)) then
        if children[npc] then
            child(e, phrase, children[npc])
        elseif npc == 760109 and client:IsTaskActivityActive(infiltrating, 0) and disguised(e) then
            client:UpdateTaskActivity(infiltrating, 0, 1)
            e.self:Say("Take the lower shift. Start with Yarin, then see Plinki and Orson.")
        elseif npc == 760021 and client:IsTaskActivityActive(operation, 3) and disguised(e) then
            client:UpdateTaskActivity(operation, 3, 1)
            e.self:Say("The intake records are clear. I'll take it from here.")
        elseif npc == 760117 and client:IsTaskActivityActive(dead_gnomes, 3) and disguised(e) then
            client:UpdateTaskActivity(dead_gnomes, 3, 1)
            e.self:Say("Now we can put names to the missing workers. I'll tell their families.")
        end
    end
end

function M.guide(e, task)
    local row = missions[task]
    local instance = eq.get_zone_instance_id()
    if not row or instance == 0 or not matches(e, row.version, row.spawn) then
        return
    end
    local phrase, client = words(e), e.other
    if phrase == "leave" then
        client:MovePC(zone, -75, -123, -2.04607, 347)
    elseif phrase:match("^hail") then
        if client:IsTaskActivityActive(task, 0) and client:GetSharedTaskInstanceID(task, zone, row.version) == instance then
            e.self:Say(row.briefing)
        else
            e.self:Say("Open the cache once the court is secure, or say " .. link("leave") .. " to return.")
        end
    end
end

return M
