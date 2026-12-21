local raid=require("rof2_hot_late_raid_encounters")
function event_say(e) raid.say(e,"awakening") end
function event_timer(e) raid.timer(e) end
