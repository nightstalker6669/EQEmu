
local shard_arc = require("shards_partisan")
local shard_previous_event_enter_zone = event_enter_zone
function event_enter_zone(e)
    if shard_previous_event_enter_zone then local old_result=shard_previous_event_enter_zone(e);if old_result and old_result ~= 0 then return old_result end end
    shard_arc.enter(e.self)
end
local shard_previous_event_player_pickup = event_player_pickup
function event_player_pickup(e)
    if shard_previous_event_player_pickup then local old_result=shard_previous_event_player_pickup(e);if old_result and old_result ~= 0 then return old_result end end
    shard_arc.pickup(e)
end
local shard_previous_event_loot = event_loot
function event_loot(e)
    if shard_previous_event_loot then local old_result=shard_previous_event_loot(e);if old_result and old_result ~= 0 then return old_result end end
    shard_arc.loot(e)
end
local shard_previous_event_combine_validate = event_combine_validate
function event_combine_validate(e)
    if shard_previous_event_combine_validate then local old_result=shard_previous_event_combine_validate(e);if old_result and old_result ~= 0 then return old_result end end
    return shard_arc.combine_validate(e)
end
local shard_previous_event_combine_success = event_combine_success
function event_combine_success(e)
    if shard_previous_event_combine_success then local old_result=shard_previous_event_combine_success(e);if old_result and old_result ~= 0 then return old_result end end
    shard_arc.combine_success(e)
end
local shard_previous_event_timer = event_timer
function event_timer(e)
    if shard_previous_event_timer then local old_result=shard_previous_event_timer(e);if old_result and old_result ~= 0 then return old_result end end
    if e.timer == "shard_partisan" then shard_arc.tick(e.self) end
end
local shard_previous_event_task_stage_complete = event_task_stage_complete
function event_task_stage_complete(e)
    if shard_previous_event_task_stage_complete then local old_result=shard_previous_event_task_stage_complete(e);if old_result and old_result ~= 0 then return old_result end end
    shard_arc.stage(e)
end
local shard_previous_event_task_accepted = event_task_accepted
function event_task_accepted(e)
    if shard_previous_event_task_accepted then local old_result=shard_previous_event_task_accepted(e);if old_result and old_result ~= 0 then return old_result end end
    shard_arc.accepted(e)
end
local shard_previous_event_task_complete = event_task_complete
function event_task_complete(e)
    if shard_previous_event_task_complete then local old_result=shard_previous_event_task_complete(e);if old_result and old_result ~= 0 then return old_result end end
    shard_arc.complete(e)
end
local shard_previous_event_click_door = event_click_door
function event_click_door(e)
    if shard_previous_event_click_door then local old_result=shard_previous_event_click_door(e);if old_result and old_result ~= 0 then return old_result end end
    return shard_arc.door(e)
end

local final_arc = require("final_rof_progression")
local raid_admission = require("rof_tier_one_raid_admission")
local previous_fear_shield_click = event_click_door
function event_click_door(e)
    local result = previous_fear_shield_click(e)
    if result and result ~= 0 then return result end
    if final_arc.shield(e) then return 1 end
    if raid_admission.east_click(e) then return 1 end
    return result
end

local previous_raid_popup = event_popup_response
function event_popup_response(e)
    if raid_admission.east_confirm(e) then return 1 end
    if previous_raid_popup then return previous_raid_popup(e) end
end
