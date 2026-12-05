function event_say(e)
    if require("rof_tier_two_raid_admission").say(e, "oak") then return end

    require("evantil_progression").yioan(e)
end
