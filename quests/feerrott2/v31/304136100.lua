local encounters = require("rof2_hot_tier1_raids")
function event_say(e) encounters.say(e,"ritual") end
function event_timer(e) encounters.timer(e) end
