local tasks = {
    { id = 3040488, keyword = "help", label = "check the rescue line",
        brief = "The scavengers cut off our surveyor. Clear the supply line, find him below the ice shelf, then bring me his report." },
    { id = 3040489, keyword = "speak", label = "survey the clutch route",
        brief = "Asupi has marked a route where we can observe the clutches from dry ground. Follow the two survey marks and report what you saw." },
    { id = 3040490, keyword = "dispense", label = "watch the decoy shelf",
        brief = "The broodmother has a way to draw the predators away from her clutch. Speak with her first and follow the lookout route." },
}

function event_say(e)
    local zone = eq.get_zone()
    if not e.other.valid or zone:GetZoneID() ~= 757 or zone:GetInstanceID() ~= 0 or
        zone:GetInstanceVersion() ~= 0 or e.self:GetSpawnPointID() ~= 152168 then
        return
    end

    local next_task
    for _, task in ipairs(tasks) do
        if not e.other:IsTaskCompleted(task.id) then
            next_task = task
            break
        end
    end

    local message = e.message:lower()
    if message:match("^hail") then
        if not next_task then
            e.self:Say("You have done all I asked. Glimkar needs a group to investigate the chamber beyond the survey line.")
        elseif e.other:IsTaskActive(next_task.id) then
            e.self:Say(next_task.brief)
        else
            e.self:Say("I need someone to " .. eq.say_link(next_task.keyword, false, next_task.label) .. ".")
        end
    elseif next_task and message == next_task.keyword and not e.other:IsTaskActive(next_task.id) then
        eq.task_selector({next_task.id})
    end
end
