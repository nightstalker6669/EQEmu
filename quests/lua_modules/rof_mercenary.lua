local config = require("rof_mercenary_data")
local M = {}
local CURSOR_SLOT = 33

local function public_zone(zone)
    return eq.get_zone_id() == zone and eq.get_zone_instance_version() == 0 and eq.get_zone_instance_id() == 0
end

local function phrase(e)
    return tostring(e.message or ""):lower():match("^%s*(.-)%s*$")
end

local function matches_contact(row, npc)
    return public_zone(row.zone) and npc:GetSpawnPointID() == row.spawn
end

local function is_eligible(client, route)
    return client:GetLevel() >= route.level and not client:IsTaskActive(route.task)
        and (route.repeatable or not client:IsTaskCompleted(route.task))
        and (not route.prerequisite or client:IsTaskCompleted(route.prerequisite))
end

local function link(keyword)
    return eq.say_link(keyword, false, keyword)
end

local function issue_supply(e, player, wanted, supplies)
    if not supplies then
        return false
    end

    local recognized = false
    for _, row in ipairs(supplies) do
        if wanted == row.keyword and matches_contact(row, e.self) and
            player:IsTaskActivityActive(row.task, row.activity) then
            recognized = true
            local missing = row.count - player:CountItem(row.item)
            if missing > 0 and player:GetItemIDAt(CURSOR_SLOT) <= 0 then
                player:SummonItem(row.item, missing)
                return true
            end
        end
    end
    return recognized
end

function M.offer(e)
    local npc, client, wanted = e.self, e.other, phrase(e)
    local npc_type = npc:GetNPCTypeID()
    if not client or not client.valid or not client:IsClient() then
        return false
    end
    client = client:CastToClient()
    if issue_supply(e, client, wanted, config.supplies[npc_type]) then
        return true
    end

    local links, offered, shown = {}, {}, {}
    local recognized = false
    for _, row in ipairs(config.givers[npc_type] or {}) do
        if matches_contact(row, npc) then
            local eligible = is_eligible(client, row)
            if wanted == row.keyword then
                recognized = true
                if eligible then
                    offered[#offered + 1] = row.task
                end
            elseif wanted == "hail" and eligible and not shown[row.keyword] then
                shown[row.keyword] = true
                links[#links + 1] = link(row.keyword)
            end
        end
    end
    if wanted == "hail" then
        for _, row in ipairs(config.supplies[npc_type] or {}) do
            if matches_contact(row, npc) and client:IsTaskActivityActive(row.task, row.activity) and
                client:CountItem(row.item) < row.count and not shown[row.keyword] then
                shown[row.keyword] = true
                links[#links + 1] = link(row.keyword)
            end
        end
    end
    if #offered > 0 then
        eq.task_selector(offered)
        return true
    elseif recognized then
        npc:Say("There is no assignment I can offer you for that request right now.")
        return true
    elseif #links > 0 then
        npc:Say("If you have time to help, ask about " .. table.concat(links, ", ") .. ".")
        return true
    end
    return false
end

function M.death(e)
    local npc, killer = e.self, e.other
    local sources = config.drops[npc:GetNPCTypeID()]
    if not sources or not killer or not killer.valid then
        return
    end
    if killer:IsPet() then
        killer = killer:GetOwner()
    end
    if not killer or not killer.valid or not killer:IsClient() then
        return
    end
    local client = killer:CastToClient()
    for _, row in ipairs(sources) do
        if public_zone(row.zone) and client:IsTaskActivityActive(row.task, row.activity)
            and not npc:HasItem(row.item) then
            npc:AddItem(row.item, row.count)
        end
    end
end

return M
