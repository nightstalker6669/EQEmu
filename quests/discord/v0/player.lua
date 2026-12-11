local missions = require("rof2_sod_void_f")
function event_say(e) missions.telivar(e) end
local raid = require("rof2_sod_void_g")
function event_click_door(e) return raid.tower_door(e) end
