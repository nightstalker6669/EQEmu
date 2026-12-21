local admission=require("rof2_hot_tier2_admission")
local route=require("rof2_hot_tier2_data").well
function event_say(e) admission.contact(e,route) end
