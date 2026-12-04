-- EQQuests 6017-6024; explicitly mapped server tasks. Nine-task challenge remains unimplemented.
local work = {910001,910002,910003,910004,910005,910006,910007,910008,304120100}
function event_say(e)
    local message = e.message:lower()
    if message:find("hail", 1, true) or message:find("work", 1, true) then
        if e.other:GetLevel() < 85 then
            e.self:Say("You need more experience before taking on my hunting work. Return at level 85.")
        elseif not e.other:IsTaskCompleted(910000) then
            e.self:Say("Finish Overseer Drent's welcome survey before asking me for hunting work.")
        elseif message:find("work", 1, true) then
            e.self:Say("Choose your hunt, and keep your equipment in one piece.")
            eq.task_selector(work)
        else
            e.self:Say("The landing has no shortage of troublesome creatures. Are you ready for [work]?")
        end
    end
end
function event_trade(e)
    require("items").return_items(e.self, e.other, e.trade)
end
