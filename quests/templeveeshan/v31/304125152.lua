local raid = require("rof_tier_two_raid")
function event_say(e) raid.say(e, "corrupted_tov", 11) end
function event_timer(e) raid.timer(e) end
