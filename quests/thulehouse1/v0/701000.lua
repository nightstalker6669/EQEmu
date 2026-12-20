local admission = require("rof2_hot_raid_admission")
local route = require("rof2_hot_raid_data").ritual
function event_say(e) admission.contact(e,route) end
