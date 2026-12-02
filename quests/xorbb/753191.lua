local gems_mission = 3040495

function event_say(e)
    local client = e.other
    if not client or not client.valid or eq.get_zone_id() ~= 753 or
        eq.get_zone_instance_version() ~= 0 or eq.get_zone_instance_id() ~= 0 or
        e.self:GetSpawnPointID() ~= 156118 then
        return
    end

    local message = tostring(e.message or ''):lower()
    local active = client:IsTaskActive(gems_mission)
    if message == "help" and not active then
        eq.task_selector({gems_mission})
    elseif message == "ready" and active then
        if client:GetSharedTaskInstanceID(gems_mission, 753, 23) ~= 0 then
            client:MovePCDynamicZone(753, 23)
        else
            e.self:Say("Your group has no passage to the assay station.")
        end
    elseif message:match("^hail") then
        if active then
            e.self:Say("Say " .. eq.say_link("ready", false, "ready") .. " when your group is ready to go.")
        else
            e.self:Say("My crew left two samples behind. Ask me for " .. eq.say_link("help", false, "help") ..
                " if you'd like to retrieve them with your group.")
        end
    end
end
