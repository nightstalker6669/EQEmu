local encounters=require("rof2_hot_tier2_raids")
function event_spawn(e)
    -- The worker may still have the pre-update NPC type cached.
    e.self:SetSpecialAbility(21,1)
end
function event_damage_taken(e) return encounters.damage(e) end
function event_death_complete(e) encounters.death(e) end
