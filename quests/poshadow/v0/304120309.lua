local mercenary = require("rof_mercenary")
function event_say(e)
    mercenary.offer(e)
end
local mercenary_items = require("items")
function event_trade(e)
    mercenary_items.return_items(e.self, e.other, e.trade)
end
