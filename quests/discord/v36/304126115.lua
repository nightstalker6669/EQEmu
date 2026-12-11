local missions = require("rof2_sod_void_f")
function event_say(e) missions.guide(e,4) end
function event_timer(e) missions.escort_timer(e) end
