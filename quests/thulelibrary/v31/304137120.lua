local encounters=require("rof2_hot_tier2_raids")
function event_say(e) encounters.say(e,"library") end
function event_timer(e) encounters.timer(e) end
