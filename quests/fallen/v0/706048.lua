local admission=require("rof2_hot_tier2_admission")
local route=require("rof2_hot_tier2_data").erudin
local prerequisite=require("hot_public_prerequisites")
function event_say(e)
    if not admission.contact(e,route) then prerequisite.say(e) end
end
