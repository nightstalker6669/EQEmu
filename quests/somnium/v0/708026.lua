local late_admission=require("rof2_hot_late_raid_admission")
local late_route=require("rof2_hot_late_raid_data").sanctum
function event_say(e) late_admission.contact(e,late_route) end
