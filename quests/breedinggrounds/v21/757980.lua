local mission = 3040491

function event_say(e)
    local zone = eq.get_zone()
    local instance = zone:GetInstanceID()
    if not e.other.valid or zone:GetZoneID() ~= 757 or zone:GetInstanceVersion() ~= 21 or
        instance == 0 or e.self:GetSpawnPointID() ~= 304102366 then
        return
    end

    local message = e.message:lower()
    if message == "leave" then
        e.other:MovePC(757, 421, 643, -35.963, 85)
        return
    end
    if not message:match("^hail") then
        return
    end
    if e.other:GetSharedTaskInstanceID(mission, 757, 21) ~= instance then
        e.self:Say("Say " .. eq.say_link("leave", false, "leave") .. " when you are ready to return.")
    elseif e.other:IsTaskActivityActive(mission, 5) or e.other:IsTaskActivityActive(mission, 6) then
        e.self:Say("The rift is quiet. Take what you can carry from the field cache. Target it and use Open.")
    else
        e.self:Say("Clear the scout and sentinel. Check the cold rift at the bend, then take down its warden and report here.")
    end
end
