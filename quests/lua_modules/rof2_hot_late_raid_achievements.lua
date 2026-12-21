local read=require("rof2_dodh_scene_receipts").read_one
local M={}

-- Each pair is the installed HoT achievement and its required component.
local events={
    [304136001]={1870040,1870040},
    [304136002]={1870140,1870140},
    [304137001]={1870340,1870340},
    [304137002]={1870540,1870540},
    [304137003]={1870440,1870440},
    [304137004]={1870640,1870640},
    [304138001]={1870240,1870240},
    [304138002]={1871040,1871040},
    [304138003]={1870940,1870940},
    [304138004]={1871140,1871140},
    [304138005]={1870740,1870740},
    [304138006]={1870840,1870840},
    [304138007]={1870840,1870841},
    [304138008]={1870840,1870842},
    [304138009]={1870840,1870843},
    [304138010]={1870840,1870844},
    [304138011]={1870840,1870845},
    [304138012]={1870840,1870846},
}
local function eligible(c)
    return c and c.valid and not c:GetGM()
end

local function grant(c, achievement, component)
    if not c:HasCompletedAchievement(achievement) then
        c:SetAchievementProgress(achievement,1,component,1,false)
    end
end

function M.sync(c)
    if not eligible(c) then return end
    local id=c:CharacterID()
    local row=read([[SELECT GROUP_CONCAT(DISTINCT v.event_id ORDER BY v.event_id),
        EXISTS(SELECT 1 FROM hot_tier2_rusty_gate_flags f
            JOIN hot_tier2_raid_victories k USING(dz_uuid,event_id,character_id)
            JOIN hot_tier2_raid_events e USING(dz_uuid,event_id) WHERE f.character_id=? AND f.clicked_at>0),
        EXISTS(SELECT 1 FROM hot_late_gate_flags f
            JOIN hot_late_raid_victories k USING(dz_uuid,event_id,character_id)
            JOIN hot_late_raid_events e USING(dz_uuid,event_id) WHERE f.character_id=? AND f.key_item=56723 AND f.clicked_at>0),
        EXISTS(SELECT 1 FROM hot_late_gate_flags f
            JOIN hot_late_raid_victories k USING(dz_uuid,event_id,character_id)
            JOIN hot_late_raid_events e USING(dz_uuid,event_id) WHERE f.character_id=? AND f.key_item=56725 AND f.clicked_at>0)
        FROM (
            SELECT w.event_id FROM hot_tier1_raid_victories w JOIN hot_tier1_raid_events e USING(dz_uuid,event_id)
            WHERE w.character_id=?
            UNION ALL
            SELECT w.event_id FROM hot_tier2_raid_victories w JOIN hot_tier2_raid_events e USING(dz_uuid,event_id)
            WHERE w.character_id=?
            UNION ALL
            SELECT w.event_id FROM hot_late_raid_victories w JOIN hot_late_raid_events e USING(dz_uuid,event_id)
            WHERE w.character_id=? AND (w.event_id<304138006 OR
                (SELECT COUNT(*) FROM hot_late_raid_victories h
                    JOIN hot_late_raid_events x USING(dz_uuid,event_id)
                    WHERE h.character_id=w.character_id AND h.dz_uuid=w.dz_uuid
                        AND x.instance_id=e.instance_id AND h.event_id BETWEEN 304138006 AND w.event_id
                )=w.event_id-304138005)
        ) v]],{id,id,id,id,id,id})
    if not row then return end
    for win in tostring(row[1] or ""):gmatch("%d+") do
        local binding=events[tonumber(win)]
        if binding then grant(c,binding[1],binding[2]) end
    end
    for j=2,4 do
        local a=1800043+j
        if tonumber(row[j])==1 then grant(c,a,a) end
    end
end

function M.award(event,c)
    if event and events[event.id] then M.sync(c) end
end

return M
