local progression = require("chapterhouse_progression")
function event_say(e)
    if require("rof_tier_two_raid_admission").say(e, "chapterhouse") then return end
 progression.contact(e, 760003) end
