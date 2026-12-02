local mission = 3040494

function event_say(e)
    local client = e.other
    local instance = eq.get_zone_instance_id()
    if not client.valid or eq.get_zone_id() ~= 753 or eq.get_zone_instance_version() ~= 22 or
        instance == 0 or e.self:GetSpawnPointID() ~= 304102406 then
        return
    end

    local message = e.message:lower()
    if message == "leave" then
        client:MovePC(753, -945, -1410, 105.6255, 215)
    elseif message:match("^hail") then
        if client:IsTaskActivityActive(mission, 0) and client:GetSharedTaskInstanceID(mission, 753, 22) == instance then
            e.self:Say("Take out the two ridge watchers, then find their survey post. The crownbound overseer is working just beyond it.")
        elseif client:IsTaskActivityActive(mission, 5) or client:IsTaskActivityActive(mission, 6) then
            e.self:Say("We can reopen the ridge path. Check our cache by the arrival ledge.")
        else
            e.self:Say("Say " .. eq.say_link("leave", false, "leave") .. " when you are ready to return.")
        end
    end
end
