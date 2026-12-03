local final_arc = require("final_rof_progression")
function event_say(e) final_arc.request(e, 304105172, false) end
function event_spawn(e) final_arc.city_proximity(e) end
function event_enter(e) final_arc.city_entry(e) end
