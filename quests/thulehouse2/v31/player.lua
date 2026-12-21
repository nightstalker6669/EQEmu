local admission = require("rof2_hot_late_raid_admission")
local guardian = require("rof2_hot_late_raid_data").guardian
local achievements = require("rof2_hot_late_raid_achievements")

function event_enter_zone(e)
    if admission.scope(e.self, guardian) then
        achievements.sync(e.self)
    end
end
