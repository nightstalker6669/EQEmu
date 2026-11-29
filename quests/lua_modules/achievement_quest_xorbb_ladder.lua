-- The stock client ladder lasts for the recipient's loaded zone scene.
local D=require('achievement_quest_xorbb_data')
local P=require('achievement_quest_xorbb_ladder_data')
local G=require('achievement_quest_xorbb_ground')
local M={}
local SENT='rof2.xorbb.ladder.stock_sent'
local TASK, LOOT_ACTIVITY, LADDER_ITEM=3040474,7,66508
local function yes(value) return value==true or value==1 end
local function eligible(c)
 return c and c.valid and ClientVersion and c:GetClientVersion()==ClientVersion.RoF2
  and eq.get_zone_id()==753 and eq.get_zone_instance_id()==0 and eq.get_zone_instance_version()==0
  and D.enabled==true and D.ready[TASK]==true and P.geometry_ready==true and D.can_use_partisans(c)
  and yes(c:IsTaskActive(TASK)) and yes(c:IsTaskActivityActive(TASK,LOOT_ACTIVITY))
end
local function tree_ready()
 local t=P.tree
 local tree=eq.get_entity_list():GetDoorsByDoorID(t.native_door_id)
 return tree and tree.valid and tree:GetDoorDBID()==t.db_id and tree:GetDoorID()==t.native_door_id
  and tree:GetDoorName()==t.model and tree:GetSize()==t.size and tree:GetOpenType()==t.open_type
  and tree:GetIncline()==t.incline and math.abs(tree:GetHeading()-t.heading)<=t.tolerance
  and math.abs(tree:GetX()-t.x)<=t.tolerance and math.abs(tree:GetY()-t.y)<=t.tolerance
  and math.abs(tree:GetZ()-t.z)<=t.tolerance
end
local function ladder_packet()
 local ok,actor=pcall(function() return Packet(0x35ea,88,true) end)
 if not ok or not actor or not actor.valid or actor:GetSize()~=88 or actor:GetRawOpcode()~=0x35ea then return nil end
 actor:WriteString(0x10,'XORBB_FOREST_LADDER')
 actor:WriteString(0x24,P.model)
 actor:WriteFloat(0x40,P.scale)
 actor:WriteFloat(0x44,P.y)
 actor:WriteFloat(0x48,P.x)
 actor:WriteFloat(0x4c,P.z)
 actor:WriteFloat(0x50,P.heading)
 actor:WriteFloat(0x54,P.pitch)
 return actor
end
function M.click(e)
 local c=e.self
 if tonumber(e.item_id)~=LADDER_ITEM or not eligible(c) then return 0 end
 local slot=tonumber(e.slot_id)
 if not slot or c:GetItemIDAt(slot)~=LADDER_ITEM then return 1 end
 local dx,dy=c:GetX()-P.x,c:GetY()-P.y
 if dx*dx+dy*dy>12*12 or math.abs(c:GetZ()-P.floor)>10 then
  c:Message(15,'Use the ladder at the foot of the tree.')
  return 1
 end
 if not tree_ready() then return 1 end
 local actor
 if c:GetEntityVariable(SENT)~='1' then
  actor=ladder_packet()
  if not actor then return 1 end
 end
 -- The ground module tags the real 66505 entity with its exact task and owner.
 -- Only native pickup of that entity can commit Loot credit.
 local note=G.place(c,'forest_note')
 if not note then return 1 end
 if actor then
  c:SetEntityVariable(SENT,'1')
  c:QueuePacket(actor,true)
 end
 return 1
end

-- Keep the actor and deduplication marker through note pickup, descent and
-- task closure. The existing zone/disconnect hooks clean the owned note.
-- No same-scene actor deletion has been verified by the May client.
function M.clear() return true end
function M.accepted() end
function M.stage() end
function M.closed() end
return M
