local bait = 3040490
local rise = 3040491
local mission = 3040492

function event_say(e)
    if require("rof_tier_two_raid_admission").say(e, "zalikor") then return end

    if not e.other.valid then
        return
    end

    local message = e.message:lower()
    if message:match("^hail") and e.other:IsTaskActivityActive(bait, 0) then
        e.self:Say("We moved the clutch and left a shell where the predators have been hunting. Check that shelf and drive off anything stalking the nests.")
        return
    elseif message:match("^hail") and e.other:IsTaskActivityActive(bait, 3) then
        e.self:Say("Then we know where they are hunting. Tell Sukar to keep his crew away from that shelf.")
        return
    end

    local zone = eq.get_zone()
    if zone:GetZoneID() ~= 757 or zone:GetInstanceID() ~= 0 or
        zone:GetInstanceVersion() ~= 0 or e.self:GetSpawnPointID() ~= 152281 then
        return
    end

    local active = e.other:IsTaskActive(mission)
    if message:match("^hail") then
        if active then
            e.self:Say("When your group is ready, tell me to " .. eq.say_link("go", false, "open the passage") .. ".")
        else
            e.self:Say("Zalikor has cut off our lower brood. If you are ready to stop the " ..
                eq.say_link("slaughter", false, "slaughter") .. ", speak up.")
        end
    elseif message == "slaughter" and not active then
        for task = 3040488, rise do
            if not e.other:IsTaskCompleted(task) then
                e.self:Say("First finish Sukar's work and help Glimkar in the lower passages. Then I will trust you with this brood.")
                return
            end
        end
        eq.task_selector({mission})
    elseif message == "go" and active then
        if e.other:GetSharedTaskInstanceID(mission, 757, 22) == 0 then
            e.self:Say("I can't open your group's passage. Check that your mission is still active.")
            return
        end
        e.other:MovePCDynamicZone(757, 22)
    end
end
