local final_arc = require("final_rof_progression")
local raid_admission = require("rof_tier_one_raid_admission")

function event_say(e)
    if not raid_admission.say(e, "crystal") then final_arc.request(e, 756070, false) end
end
