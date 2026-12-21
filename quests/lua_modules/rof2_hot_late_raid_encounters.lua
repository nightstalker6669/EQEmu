local admission = require("rof2_hot_late_raid_admission")
local data = require("rof2_hot_late_raid_data")
local runtime = require("rof2_dodh_raid_runtime")
local progression = require("rof2_por_progression")
local read = require("rof2_dodh_scene_receipts").read_one
local achievements = require("rof2_hot_late_raid_achievements")

local M = {}
local encounter
local serial = 0
local timer = "hot_late_raid_encounter"
local occurrence_var = "dodh_raid:occurrence"
local flee_immunity = 21

local function near(entity, point, range)
    local dx = entity:GetX() - point[1]
    local dy = entity:GetY() - point[2]
    local dz = entity:GetZ() - point[3]
    return dx * dx + dy * dy + dz * dz <= range * range
end

local function present(c, route, event, dz)
    if not c or not c.valid or c:GetGM() or c:GetHP() <= 0 or not near(c, event.boss_point, event.radius) then
        return false
    end
    local assigned = runtime.scope(c, route)
    return assigned and assigned:GetUUID() == dz:GetUUID()
end

local function fighter(c)
    return present(c, encounter.route, encounter.event, encounter.dz) and encounter.cohort[c:CharacterID()]
end

local function announce(message)
    if encounter.guide.valid then encounter.guide:Say(message) end
end

local function won(event, dz)
    return read("SELECT 1 FROM hot_late_raid_events WHERE dz_uuid=? AND instance_id=? AND event_id=?",
        {dz:GetUUID(), dz:GetInstanceID(), event.id})
end

local function personally_won(event, dz, char)
    return read([[SELECT 1 FROM hot_late_raid_events e
        JOIN hot_late_raid_victories v ON v.dz_uuid=e.dz_uuid AND v.event_id=e.event_id
        WHERE e.dz_uuid=? AND e.instance_id=? AND e.event_id=? AND v.character_id=?]],
        {dz:GetUUID(), dz:GetInstanceID(), event.id, char})
end

local function qualified(c, route, dz, previous)
    return admission.attends(c, route) and
        (not previous or not not personally_won(previous, dz, c:CharacterID()))
end

local function next_encounter(route, dz)
    for index, event in ipairs(route.events) do
        local victory = won(event, dz)
        if victory == nil then return nil end
        if not victory then return event, route.events[index - 1] end
    end
    return false
end

local function cache(event, dz)
    if not event.cache or not event.key_item or not event.key_count or event.key_count < 1 or
        not won(event, dz) then
        return
    end
    local entities = eq.get_entity_list()
    for npc in entities:GetNPCList().entries do
        if npc.valid and npc:GetNPCTypeID() == event.cache then return end
    end
    for corpse in entities:GetCorpseList().entries do
        if corpse.valid and corpse:IsNPCCorpse() and corpse:GetNPCTypeID() == event.cache then return end
    end
    local npc = runtime.spawn_owned(event.cache, event.cache_point, dz:GetUUID())
    if npc then
        for _ = 1, event.key_count do
            npc:AddItem(event.key_item, 1, false)
        end
    end
end

local function owned(ref)
    return ref and runtime.owned(encounter.mark, ref.id, ref.type)
end

local function spawn(type_id, point, hp)
    local npc = runtime.spawn_owned(type_id, point, encounter.mark)
    if not npc then
        encounter.failed = true
        return
    end
    if hp then
        npc:SetSpecialAbility(flee_immunity, 1)
        npc:ModifyNPCStat("max_hp", tostring(hp))
        npc:SetHP(npc:GetMaxHP())
    end
    return {id=npc:GetID(), type=type_id, point=point, combat=hp ~= nil}
end

local function depop(ref)
    local npc = owned(ref)
    if npc then npc:Depop(false) end
end

local function clear_phase()
    if not encounter.phase then return end
    for _, ref in pairs(encounter.phase.targets) do depop(ref) end
    encounter.phase = nil
end

local function finish(message)
    announce(message)
    clear_phase()
    depop(encounter.boss)
    eq.stop_timer(timer, encounter.guide)
    encounter = nil
end

local function save()
    local event, dz = encounter.event, encounter.dz
    local connection, statement
    pcall(function()
        connection = Database(Database.Default)
        statement = connection:prepare("CALL record_hot_late_raid_win(?,?,?,?,?,?)")
        statement:execute({dz:GetID(), dz:GetUUID(), dz:GetInstanceID(), event.id, #encounter.winners,
            table.concat(encounter.winners, ",")})
    end)
    if statement then statement:close() end
    if connection then connection:close() end
    if won(event, dz) then
        local entities = eq.get_entity_list()
        for _, character in ipairs(encounter.winners) do
            local c = entities:GetClientByCharID(character)
            if fighter(c) and personally_won(event, dz, character) then achievements.award(event, c) end
        end
        cache(event, dz)
        finish("Victory is recorded. Say begin the encounter for the next challenge, claim the cache for earned loot, or return when ready.")
    end
end

local function expose()
    clear_phase()
    encounter.phase_index = encounter.phase_index + 1
    announce("The defenses are open. Strike now.")
end

local mechanics = {
    adds = "Defeat the summoned defenders before the ward reforms.",
    lure = "Draw the moving defender to the marked spot. It takes damage and can fall only inside the mark.",
    hold = "Different fighters must stand at each station, target it, say hold position, and stay within reach and sight together.",
    sequence = "Target each named station in the stated order and say read the mark. A wrong choice restarts the sequence.",
    relay = "Different fighters must approach the relay, target it, and say pass the signal.",
    pulse = "Gather at each active safe marker before the pulse lands. The ward remains closed if too few fighters reach it.",
    pair = "Defeat both defenders close together in time. If one survives the link, both return.",
    balance = "Wear both defenders down before finishing them. Neither can fall until both are weakened.",
}

local function pulse_marker(phase)
    local index = phase.pulse_index
    phase.targets[1] = spawn(phase.spec.npcs[index], phase.spec.points[index])
    phase.pulse_at = os.time() + (phase.spec.window or 12)
    announce("The next safe marker is active.")
end

local function begin_phase()
    clear_phase()
    local spec = encounter.event.phases[encounter.phase_index]
    local phase = {spec=spec, targets={}, chosen={}, ready={}, sequence_index=1, pulse_index=1,
        finish_at=os.time() + (spec.seconds or 75)}
    encounter.phase = phase
    if spec.text then announce(spec.text) end
    announce(mechanics[spec.mode])
    if spec.mode == "pulse" then
        pulse_marker(phase)
        return
    end
    local hp = encounter.event.add_hp or (4200 + 1250 * encounter.fighter_count)
    local all_mobile = spec.mode == "adds" or spec.mode == "pair" or spec.mode == "balance"
    for i, point in ipairs(spec.points) do
        local combat = all_mobile or (spec.mode == "lure" and i == 2)
        phase.targets[i] = spawn(spec.npcs[i], point, combat and hp or nil)
    end
end

local function start(e, route, event, dz, previous)
    if not present(e.other, route, event, dz) or not qualified(e.other, route, dz, previous) then
        e.other:Message(13, "Enter the encounter circle with the required personal victories before beginning.")
        return
    end
    local cohort, count = {}, 0
    for c in eq.get_entity_list():GetClientList().entries do
        if present(c, route, event, dz) and qualified(c, route, dz, previous) and not cohort[c:CharacterID()] then
            cohort[c:CharacterID()] = true
            count = count + 1
        end
    end
    if count < 3 then
        e.other:Message(13, "Gather at least three living eligible fighters in the circle.")
        return
    end
    local prefix = dz:GetUUID() .. ":hot-late-raid:"
    for npc in eq.get_entity_list():GetNPCList().entries do
        local mark = npc:GetEntityVariable(occurrence_var)
        if mark and mark:sub(1, #prefix) == prefix then npc:Depop(false) end
    end
    serial = serial + 1
    local now = os.time()
    encounter = {
        route=route, event=event, previous=previous, dz=dz, guide=e.self, cohort=cohort,
        fighter_count=count, phase_index=1, deadline=now + 900, mark=prefix .. now .. ":" .. serial,
    }
    encounter.boss = spawn(event.boss, event.boss_point, event.hp or (54000 + 14500 * count))
    announce((event.name or "The challenge") .. " begins.")
    eq.set_timer(timer, 1000, e.self)
end

function M.say(e, key)
    local route = data[key]
    if not route or not runtime.actor(e.self, route.guide) then return end
    local dz = admission.scope(e.other, route)
    if not dz then return end
    local phrase = progression.words(e)
    if phrase == "hail" or phrase == "return" then achievements.sync(e.other) end
    if phrase == "return" then
        admission.return_to_contact(e.other, route)
        return
    end
    if phrase == "claim the cache" then
        for _, event in ipairs(route.events) do
            if event.key_count and personally_won(event, dz, e.other:CharacterID()) then
                cache(event, dz)
            end
        end
        return
    end
    if encounter then
        if phrase == "reset the encounter" and not encounter.winners and dz:GetUUID() == encounter.dz:GetUUID() and
            dz:GetLeaderName() == e.other:GetName() then
            finish("The unfinished challenge resets. Recorded victories remain.")
        else
            e.self:Say("The current challenge is active.")
        end
        return
    end
    local event, previous = next_encounter(route, dz)
    if event == nil then
        e.self:Say("The encounter ledger is temporarily unavailable.")
    elseif not event then
        e.self:Say("Every challenge in this expedition is complete. Say claim the cache or return.")
    elseif phrase == "begin the encounter" and dz:GetLeaderName() == e.other:GetName() then
        start(e, route, event, dz, previous)
    else
        e.self:Say((event.name or "The next challenge") ..
            " is available. Gather in the circle. The expedition leader can say begin the encounter.")
    end
end

local function control_at(phase, e)
    local range = phase.spec.range or 9
    for index, ref in pairs(phase.targets) do
        local npc = owned(ref)
        if not ref.combat and npc and npc:GetID() == e.self:GetID() and near(e.other, ref.point, range)
            and npc:CheckLoS(e.other) then
            return index
        end
    end
end

function M.control(e)
    if not encounter or encounter.failed or encounter.winners or not encounter.phase or not fighter(e.other) then
        return
    end
    local phase = encounter.phase
    local phrase = progression.words(e)
    local mode = phase.spec.mode
    if (mode ~= "hold" or phrase ~= "hold position") and (mode ~= "sequence" or phrase ~= "read the mark")
        and (mode ~= "relay" or phrase ~= "pass the signal") then
        return
    end
    local index = control_at(phase, e)
    if not index then return end
    local character = e.other:CharacterID()
    if mode == "hold" then
        phase.chosen[index] = character
        e.other:Message(15, "Maintain line of sight and stay at this station.")
    elseif mode == "sequence" then
        if index ~= phase.spec.order[phase.sequence_index] then
            phase.sequence_index = 1
            announce("The sequence was interrupted. Start again.")
            if phase.spec.text then announce(phase.spec.text) end
            return
        end
        phase.sequence_index = phase.sequence_index + 1
        if phase.sequence_index > #phase.spec.order then expose() end
    elseif not phase.chosen[character] then
        phase.chosen[character] = true
        phase.signals = (phase.signals or 0) + 1
        if phase.signals >= (phase.spec.minimum or 3) then expose() end
    end
end

local function balanced_damage(phase, index, npc, damage)
    if phase.open then return 0 end
    local floor_hp = math.floor(npc:GetMaxHP() * 0.20)
    local room = npc:GetHP() - floor_hp
    if damage < room then return 0 end
    phase.ready[index] = true
    for i in ipairs(phase.spec.npcs) do
        if not phase.ready[i] then return room > 0 and room or -1 end
    end
    phase.open = true
    announce("Both defenders are weakened. Finish them.")
    return room > 0 and room or -1
end

function M.damage(e)
    if not encounter or encounter.failed or encounter.winners or not fighter(runtime.owner(e.other)) then return -1 end
    local boss = owned(encounter.boss)
    if boss and boss:GetID() == e.self:GetID() then
        if encounter.phase then return -1 end
        local next_stage = encounter.event.phases[encounter.phase_index]
        if next_stage then
            local room = boss:GetHP() - math.floor(boss:GetMaxHP() * next_stage.percent / 100)
            if e.damage >= room then
                begin_phase()
                return room > 0 and room or -1
            end
        end
        return 0
    end
    local phase = encounter.phase
    if not phase then return -1 end
    for index, ref in pairs(phase.targets) do
        if ref.combat and ref.id == e.self:GetID() and owned(ref) then
            if phase.spec.mode == "lure" and not near(e.self, phase.spec.points[1], phase.spec.range or 10) then
                return -1
            end
            if phase.spec.mode == "balance" then return balanced_damage(phase, index, e.self, e.damage) end
            return 0
        end
    end
    return -1
end

local function defeat_target(e, phase)
    local mode = phase.spec.mode
    for index, ref in pairs(phase.targets) do
        if ref.combat and ref.id == e.killed_entity_id and ref.type == e.self:GetNPCTypeID() then
            phase.targets[index] = nil
            if (mode == "lure" and not near(e.self, phase.spec.points[1], phase.spec.range or 10))
                or (mode == "balance" and not phase.open)
                or (mode == "pair" and phase.pair_at and os.time() >= phase.pair_at) then
                begin_phase()
                return true
            end
            if mode == "pair" and not phase.pair_at then phase.pair_at = os.time() + (phase.spec.window or 12) end
            for _, remaining in pairs(phase.targets) do
                if remaining.combat then return true end
            end
            expose()
            return true
        end
    end
    return false
end

function M.death(e)
    if not encounter or encounter.failed or encounter.winners or not fighter(runtime.owner(e.other))
        or e.self:GetEntityVariable(occurrence_var) ~= encounter.mark or not e.killed_entity_id or e.killed_entity_id == 0 then
        return
    end
    if encounter.phase then
        defeat_target(e, encounter.phase)
        return
    end
    if encounter.event.phases[encounter.phase_index] or not encounter.boss
        or encounter.boss.id ~= e.killed_entity_id or encounter.boss.type ~= e.self:GetNPCTypeID() then
        return
    end
    local winners = {}
    for c in eq.get_entity_list():GetClientList().entries do
        if fighter(c) and qualified(c, encounter.route, encounter.dz, encounter.previous) then
            winners[#winners + 1] = c:CharacterID()
        end
    end
    if #winners == 0 then
        finish("No eligible fighter remained to record the victory.")
        return
    end
    table.sort(winners)
    encounter.boss = nil
    encounter.winners = winners
    encounter.save_until = os.time() + 30
    save()
end

local function holds_satisfied(phase)
    local holders = {}
    local entities = eq.get_entity_list()
    for i in ipairs(phase.spec.points) do
        local id = phase.chosen[i]
        if not id or holders[id] then return false end
        local c = entities:GetClientByCharID(id)
        local ref = phase.targets[i]
        local npc = owned(ref)
        if not npc or not fighter(c) or not near(c, ref.point, phase.spec.range or 9) or not npc:CheckLoS(c) then
            phase.chosen[i] = nil
            return false
        end
        holders[id] = true
    end
    return true
end

local function resolve_pulse(phase)
    local point = phase.spec.points[phase.pulse_index]
    local boss = owned(encounter.boss)
    local shelter = 0
    for c in eq.get_entity_list():GetClientList().entries do
        if fighter(c) then
            if near(c, point, phase.spec.range or 10) then
                shelter = shelter + 1
            elseif boss then
                c:Damage(boss, math.floor(c:GetMaxHP() * 0.06), 65535, 28, false)
            end
        end
    end
    if shelter < (phase.spec.minimum or 2) then
        announce("Too few fighters reached shelter. The pulse sequence resets.")
        begin_phase()
    elseif phase.pulse_index == #phase.spec.points then
        expose()
    else
        depop(phase.targets[1])
        phase.pulse_index = phase.pulse_index + 1
        pulse_marker(phase)
    end
end

local function update_phase(now)
    local phase = encounter.phase
    if not phase then return end
    if now >= phase.finish_at or (phase.pair_at and now >= phase.pair_at) then
        announce("The defenses reset this round.")
        begin_phase()
    elseif phase.spec.mode == "hold" then
        if holds_satisfied(phase) then
            phase.hold_at = phase.hold_at or now
            if now - phase.hold_at >= (phase.spec.hold or 4) then expose() end
        else
            phase.hold_at = nil
        end
    elseif phase.pulse_at and now >= phase.pulse_at then
        resolve_pulse(phase)
    end
end

local function engage(ref)
    local npc = owned(ref)
    if not npc then return end
    local top = npc:GetHateTop()
    if not near(npc, encounter.event.boss_point, encounter.event.radius + 8)
        or (top and top.valid and not fighter(runtime.owner(top))) then
        npc:WipeHateList()
        local p = ref.point
        npc:GMMove(p[1], p[2], p[3], p[4], true)
    end
    if npc:IsEngaged() then return end
    local p = {npc:GetX(), npc:GetY(), npc:GetZ()}
    local target, closest
    for c in eq.get_entity_list():GetClientList().entries do
        if fighter(c) and near(c, p, encounter.event.radius) and npc:CheckLoS(c) then
            local dx, dy = p[1] - c:GetX(), p[2] - c:GetY()
            local distance = dx * dx + dy * dy
            if not closest or distance < closest then
                target, closest = c, distance
            end
        end
    end
    if target then npc:AddToHateList(target, 1) end
end

function M.timer(e)
    if not encounter or e.timer ~= timer or not runtime.in_instance(encounter.dz)
        or e.self:GetID() ~= encounter.guide:GetID() then
        return
    end
    local now = os.time()
    if encounter.winners then
        if now >= encounter.save_until then
            finish("The victory could not be confirmed. The expedition ledger decides the result.")
        else
            save()
        end
        return
    end
    if encounter.failed or now >= encounter.deadline then
        finish("The unfinished challenge resets.")
        return
    end
    local active = false
    for c in eq.get_entity_list():GetClientList().entries do
        if fighter(c) then active = true; break end
    end
    if not active then
        encounter.empty_at = encounter.empty_at or now
        if now - encounter.empty_at >= 35 then finish("The empty challenge resets.") end
        return
    end
    encounter.empty_at = nil
    update_phase(now)
    engage(encounter.boss)
    if encounter.phase then
        for _, ref in pairs(encounter.phase.targets) do
            if ref.combat then engage(ref) end
        end
    end
end

return M
