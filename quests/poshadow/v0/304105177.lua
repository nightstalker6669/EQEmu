local final_arc = require("final_rof_progression")
function event_say(e)
    if require("rof_tier_two_raid_admission").say(e, "shadow") then return end
    final_arc.request(e, 304105177, false)
end
