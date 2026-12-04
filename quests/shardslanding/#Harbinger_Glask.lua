
local shard_arc = require("shards_partisan")
local shard_previous_event_say = event_say
function event_say(e)
    if shard_previous_event_say then local old_result=shard_previous_event_say(e);if old_result and old_result ~= 0 then return old_result end end
    shard_arc.say(e)
end
local shard_previous_event_trade = event_trade
function event_trade(e)
    if shard_previous_event_trade then local old_result=shard_previous_event_trade(e);if old_result and old_result ~= 0 then return old_result end end
    shard_arc.trade(e)
end

local final_arc = require("final_rof_progression")
local raid_admission = require("rof_tier_one_raid_admission")
local previous_hero_say = event_say
function event_say(e)
    if raid_admission.say(e, "shard") then return end
    if final_arc.request(e, 752109, true) then return end
    return previous_hero_say(e)
end
