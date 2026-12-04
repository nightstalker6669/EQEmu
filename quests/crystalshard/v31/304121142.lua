local raid = require("rof_tier_one_raid")

function event_say(e)
    raid.say(e, "crystal")
end

function event_timer(e)
    raid.timer(e)
end
