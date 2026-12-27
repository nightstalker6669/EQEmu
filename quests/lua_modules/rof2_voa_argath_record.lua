local data = require("rof2_voa_argath_data")
local read = require("rof2_dodh_scene_receipts").read_one
local runtime = require("rof2_dodh_raid_runtime")
local M = {}

local function execute(sql, args)
    local db, statement
    local ok = pcall(function()
        db = Database(Database.Default)
        statement = db:prepare(sql)
        statement:execute(args)
    end)
    if statement then statement:close() end
    if db then db:close() end
    return ok
end

function M.won(dz)
    return read("SELECT 1 FROM voa_argath_raid_events WHERE dz_uuid=? AND instance_id=?",
        {dz:GetUUID(),dz:GetInstanceID()})
end

function M.commit(dz,winners)
    if #winners<3 or #winners>54 then return false end
    execute("CALL record_voa_argath_win(?,?,?,?,?)",
        {dz:GetID(),dz:GetUUID(),dz:GetInstanceID(),#winners,table.concat(winners,",")})
    return not not M.won(dz)
end

function M.restore_lockout(dz)
    local receipt=read("SELECT GREATEST(0,UNIX_TIMESTAMP(won_at)+? - UNIX_TIMESTAMP()) FROM voa_argath_raid_events WHERE dz_uuid=? AND instance_id=?",
        {5*86400,dz:GetUUID(),dz:GetInstanceID()})
    local left=receipt and tonumber(receipt[1])
    if left and left>0 then
        if not dz:HasLockout(data.raid.victory) then dz:AddLockout(data.raid.victory,left) end
        if not dz:HasReplayLockout() then dz:AddReplayLockout(left) end
    end
    return left and left>0
end

function M.claim(client,dz)
    local character=client:CharacterID()
    if not read([[SELECT 1 FROM voa_argath_raid_members m JOIN voa_argath_raid_events e USING(dz_uuid)
            WHERE m.character_id=? AND e.dz_uuid=? AND e.instance_id=?]],
        {character,dz:GetUUID(),dz:GetInstanceID()}) then
        return false
    end
    if not client:HasCompletedAchievement(1972440) then
        client:SetAchievementProgress(1972440,1,1972440,1,false)
    end
    for _, item in ipairs(data.records) do
        if client:CountItem(item)>0 then return true end
    end
    if read("SELECT 1 FROM voa_argath_record_credit WHERE character_id=? LIMIT 1",{character}) then return true end
    client:SummonItem(data.records[1])
    return client:CountItem(data.records[1])>0
end

function M.click(e)
    local client=e.owner
    local dz=runtime.scope(client,data.raid)
    if not dz or client:GetGM() or e.self:GetID()~=data.records[1] then return 1 end
    if M.restore_lockout(dz) then
        execute([[INSERT INTO voa_argath_record_credit (character_id,dz_uuid,credited_at)
            SELECT m.character_id,m.dz_uuid,CURRENT_TIMESTAMP
              FROM voa_argath_raid_members m JOIN voa_argath_raid_events v USING(dz_uuid)
              JOIN character_expedition_lockouts l ON l.character_id=m.character_id
                AND l.from_expedition_uuid=m.dz_uuid AND l.expedition_name=? AND l.event_name=?
                AND l.expire_time>CURRENT_TIMESTAMP
             WHERE m.character_id=? AND m.dz_uuid=? AND v.instance_id=?
                AND CURRENT_TIMESTAMP < v.won_at + INTERVAL 30 MINUTE
            ON DUPLICATE KEY UPDATE credited_at=credited_at]],
            {data.raid.name,data.raid.victory,client:CharacterID(),dz:GetUUID(),dz:GetInstanceID()})
    end
    local credit=read("SELECT 1 FROM voa_argath_record_credit WHERE character_id=? AND dz_uuid=?",
        {client:CharacterID(),dz:GetUUID()})
    client:Message(credit and 15 or 13,credit and "Your Record holds the Muster victory." or
        "Your Record needs your own recent victory and active lockout in this expedition.")
    return 1
end

return M
