function event_say(e)
    if require("rof_tier_two_raid_admission").say(e, "queen") then return end

    require("grelleth_progression").ain(e)
end
