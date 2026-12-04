local raid = require("rof_tier_one_raid")

function event_say(e)
    raid.say(e, "shard")
end

function event_timer(e)
    raid.timer(e)
end
