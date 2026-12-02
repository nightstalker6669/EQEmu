local mission = 3040492

function event_say(e)
    local zone = eq.get_zone()
    local instance = zone:GetInstanceID()
    if not e.other.valid or zone:GetZoneID() ~= 757 or zone:GetInstanceVersion() ~= 22 or
        instance == 0 or e.self:GetSpawnPointID() ~= 304102378 then
        return
    end

    local message = e.message:lower()
    if message == "leave" then
        e.other:MovePC(757, 493, 432, 26.8665, 96)
    elseif message:match("^hail") then
        if e.other:IsTaskActivityActive(mission, 0) and
            e.other:GetSharedTaskInstanceID(mission, 757, 22) == instance then
            e.self:Say("Follow this gallery down. Two whelps are blocking the brood's escape. Clear them, then inspect the lower bend before you confront Zalikor.")
        else
            e.self:Say("When you are ready to return, say " .. eq.say_link("leave", false, "leave") .. ".")
        end
    end
end
