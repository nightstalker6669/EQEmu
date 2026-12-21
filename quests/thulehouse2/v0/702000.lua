local admission=require("rof2_hot_tier2_admission")
local route=require("rof2_hot_tier2_data").upper
local mission=require("hot_group_requester")
function event_say(e)
    if not admission.contact(e,route) then mission.say(e,true) end
end
