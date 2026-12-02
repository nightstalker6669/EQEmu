local mission = 3040491

function event_say(e)
    local zone = eq.get_zone()
    if not e.other.valid or zone:GetZoneID() ~= 757 or zone:GetInstanceID() ~= 0 or
        zone:GetInstanceVersion() ~= 0 or e.self:GetSpawnPointID() ~= 152300 then
        return
    end

    local message = e.message:lower()
    local active = e.other:IsTaskActive(mission)
    if message:match("^hail") then
        if active then
            e.self:Say("I can send you in when you are ready to " .. eq.say_link("depart", false, "depart") .. ".")
        else
            e.self:Say("Sukar's reports mark a chamber the fearbound have taken over. If your group is "
                .. eq.say_link("prepared", false, "prepared") .. ", I can show you where to start.")
        end
    elseif message == "prepared" and not active then
        for task = 3040488, 3040490 do
            if not e.other:IsTaskCompleted(task) then
                e.self:Say("Speak with Foreman Sukar first. I need all three reports before we send anyone inside.")
                return
            end
        end
        eq.task_selector({mission})
    elseif message == "depart" and active then
        if e.other:GetSharedTaskInstanceID(mission, 757, 21) == 0 then
            e.self:Say("Your group's passage is unavailable. Check that your mission is active.")
            return
        end
        e.other:MovePCDynamicZone(757, 21)
    end
end
