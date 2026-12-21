local routes = require("hot_alkabor_public_routes")

function event_say(e)
    routes.say(e)
end

local late_admission=require("rof2_hot_late_raid_admission")
local late_route=require("rof2_hot_late_raid_data").world
local previous_raid_contact_say=event_say
function event_say(e)
    if not late_admission.contact(e,late_route) and previous_raid_contact_say then
        previous_raid_contact_say(e)
    end
end
