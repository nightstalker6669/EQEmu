local mission = 3040493

function event_say(e)
    local instance = eq.get_zone_instance_id()
    if not e.other.valid or eq.get_zone_id() ~= 753 or eq.get_zone_instance_version() ~= 21 or
        instance == 0 or e.self:GetSpawnPointID() ~= 304102390 then
        return
    end

    local message = e.message:lower()
    if message == "leave" then
        e.other:MovePC(753, -945, -1410, 105.6255, 215)
    elseif message:match("^hail") then
        if e.other:IsTaskActivityActive(mission, 0) and
            e.other:GetSharedTaskInstanceID(mission, 753, 21) == instance then
            e.self:Say("The valley patrol has the messenger road in sight. Clear their lookout and signal keeper. Then check the ridge marker and stop their marshal.")
        elseif e.other:IsTaskActivityActive(mission, 5) or e.other:IsTaskActivityActive(mission, 6) then
            e.self:Say("The road is clear. Open the supply chest before you head back.")
        else
            e.self:Say("Say " .. eq.say_link("leave", false, "leave") .. " when you are ready to return.")
        end
    end
end
