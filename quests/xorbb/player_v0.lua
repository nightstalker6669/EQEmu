local chain = require('achievement_quest_xorbb')
local ground = require('achievement_quest_xorbb_ground')
local interactions = require('achievement_quest_xorbb_interactions')
local ladder = require('achievement_quest_xorbb_ladder')
local bats = require('achievement_quest_xorbb_bats')
local crystals = require('achievement_quest_xorbb_crystals')
local shelters = require('achievement_quest_xorbb_shelters')
local spirit = require('achievement_quest_xorbb_spirit')
local cooks = require('achievement_quest_xorbb_cooks')
local group = require('achievement_quest_xorbb_group')
local prison = require('achievement_quest_xorbb_prison')

function event_task_before_update(e)
 return chain.before_update(e)
end

function event_player_pickup(e)
 return ground.before_pickup(e)
end

function event_task_complete(e)
 chain.closed(e)
end

function event_task_fail(e)
 chain.closed(e)
end

function event_click_door(e)
 local result = interactions.door(e)
 if result ~= 0 then return result end
 return cooks.door(e)
end

function event_task_stage_complete(e)
 group.stage(e)
 interactions.stage(e)
 ladder.stage(e)
 bats.stage(e)
end

function event_task_accepted(e)
 interactions.accepted(e)
end

function event_enter_zone(e)
 interactions.refresh(e)
 bats.enter(e)
 spirit.start(e.self)
end

function event_timer(e)
 if bats.timer(e) then return end
 interactions.timer(e)
end

function event_item_click_client(e)
 return ladder.click(e)
end

local function clear_scene(client)
 ladder.clear(client)
 bats.clear(client)
 crystals.clear(client)
 spirit.clear(client)
 shelters.clear(client)
 ground.clear(client)
end

function event_zone(e)
 clear_scene(e.self)
end

function event_disconnect(e)
 clear_scene(e.self)
end

function event_cast(e)
 crystals.cast(e)
 prison.lens(e)
end
