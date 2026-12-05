local raid = require("rof_tier_two_raid")
function event_death_complete(e) raid.death(e, "zalikor", 1) end
