local spec = require("rof_corrupted_tov_data")
local runtime = require("rof2_dodh_raid_runtime")
local admission = require("rof_tier_two_raid_admission")
local route = require("rof2_por_progression")
local M = {}

local function near(client, point, limit)
    local x,y,z=client:GetX()-point[1],client:GetY()-point[2],client:GetZ()-point[3]
    return x*x+y*y+z*z <= limit*limit
end

function M.click(e)
    if not route.current(120,0,0) or not e.door or not e.door.valid
        or e.door:GetDoorID() ~= spec.crystal or not near(e.self,spec.crystal_pad,35) then return end
    for npc in eq.get_entity_list():GetNPCList().entries do
        if npc.valid and npc:GetNPCTypeID() == spec.contact
            and npc:GetEntityVariable("dodh_raid:occurrence") == spec.public_marker then return end
    end
    runtime.spawn_owned(spec.contact,spec.custodian,spec.public_marker)
end

function M.request(e)
    local client=e.other
    if not client or not client.valid or not route.current(120,0,0)
        or e.self:GetNPCTypeID() ~= spec.contact
        or e.self:GetEntityVariable("dodh_raid:occurrence") ~= spec.public_marker
        or not near(client,spec.custodian,40) then return end
    local words=route.words(e)
    if words=="enter" then
        admission.request(client,spec)
    elseif words=="ready" then
        local dz=client:GetExpedition()
        if dz.valid and dz:GetName()==spec.name and dz:GetZoneID()==spec.zone
            and dz:GetZoneVersion()==spec.version and dz:GetInstanceID()>0 then
            client:MovePCDynamicZone(spec.zone,spec.version,false)
        else
            e.self:Say("Only members of the assigned expedition can enter.")
        end
    elseif words=="claim raid winnings" then
        require("rof_tier_two_raid").reconcile(client,spec)
    elseif words=="hail" or words:match("^hail,") then
        e.self:Say("Raid leaders may ask to " .. eq.say_link("enter")
            .. ". Say " .. eq.say_link("ready") .. " when your expedition is assigned.")
    end
end

return M
