local coin = require("rof2_underfoot_coin_admission")
function event_say(e)
    if coin.public_say(e, "masked") then return end
 end
