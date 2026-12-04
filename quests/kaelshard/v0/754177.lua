local final_arc = require("final_rof_progression")
local raid_admission = require("rof_tier_one_raid_admission")

function event_say(e)
    if not raid_admission.say(e, "kael") then final_arc.request(e, 754177, false) end
end
