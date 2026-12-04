local raid = require("rof_tier_one_raid")

function event_death_complete(e)
    raid.death(e, "crystal")
end
