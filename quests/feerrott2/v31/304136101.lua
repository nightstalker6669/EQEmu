local encounters = require("rof2_hot_tier1_raids")
function event_damage_taken(e) return encounters.damage(e) end
function event_death_complete(e) encounters.death(e) end
