local mission = 3040495

function event_say(e)
    local client = e.other
    local instance = eq.get_zone_instance_id()
    if not client.valid or eq.get_zone_id() ~= 753 or eq.get_zone_instance_version() ~= 23 or
        instance == 0 or e.self:GetSpawnPointID() ~= 304102411 then
        return
    end

    local message = e.message:lower()
    if message == "leave" then
        client:MovePC(753, -305, -95, -452.3013, 353)
    elseif message:match("^hail") then
        if client:IsTaskActivityActive(mission, 0) and client:GetSharedTaskInstanceID(mission, 753, 23) == instance then
            e.self:Say("Two claim guards took our bloodstone and ruby. Recover both and check the assay mark before you confront their foreman.")
        elseif client:IsTaskActivityActive(mission, 5) or client:IsTaskActivityActive(mission, 6) then
            e.self:Say("That's enough to trace the seam. Your party can take its share from my cache.")
        else
            e.self:Say("Say " .. eq.say_link("leave", false, "leave") .. " to return to the lower tunnel.")
        end
    end
end
