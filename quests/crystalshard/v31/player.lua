local raid = require("rof_tier_one_raid")

function event_enter_zone(e)
    raid.arrival(e, "crystal")
end
