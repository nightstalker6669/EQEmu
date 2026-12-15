local amulet = require("rof2_underfoot_amulet_admission")
function event_say(e)
    if amulet.say(e,"audience") or amulet.say(e,"trials") then return end
    local c=e.other
    if c and c.valid then
        c:Message(15,"For the Trials, say "..eq.say_link("ready").." and then "..eq.say_link("time")..".")
        c:Message(15,"To seek an audience, ask for "..eq.say_link("the way").." and then "..eq.say_link("announce")..".")
    end
end
