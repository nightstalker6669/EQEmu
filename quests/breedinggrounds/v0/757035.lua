function event_say(e)
    if e.other.valid and e.message:lower():match("^hail") and
        e.other:IsTaskActivityActive(3040489, 0) then
        e.self:Say("Stay on the dry shelves. First take a bearing on the lower ledge, then make a second sighting beyond the bend. Take both bearings to Sukar.")
    end
end

local mercenary = require("rof_mercenary")
local previous_mercenary_say = event_say
function event_say(e)
    local result = previous_mercenary_say(e)
    mercenary.offer(e)
    return result
end
local mercenary_items = require("items")
function event_trade(e)
    mercenary_items.return_items(e.self, e.other, e.trade)
end
