local admission = require("rof2_hot_raid_admission")
local data = require("rof2_hot_raid_data")
local runtime = require("rof2_dodh_raid_runtime")
local progression = require("rof2_por_progression")
local read = require("rof2_dodh_scene_receipts").read_one

local M = {}
local state
local serial = 0
local timer = "hot_tier_one_encounter"

local function near(actor,point,radius)
    return (actor:GetX()-point[1])^2+(actor:GetY()-point[2])^2+(actor:GetZ()-point[3])^2<=radius^2
end

local function within(c,route,dz)
    if not c or not c.valid or c:GetGM() or c:GetHP()<=0 or not near(c,route.boss_point,route.radius) then
        return false
    end
    local assigned=runtime.scope(c,route)
    return assigned and assigned:GetUUID()==dz:GetUUID()
end

local function fighter(c)
    return within(c,state.route,state.dz) and state.cohort[c:CharacterID()]
end

local function announce(message)
    state.guide:Say(message)
end

local function live(actor)
    return actor and runtime.owned(state.mark,actor.id,actor.type)
end

local function spawn(type,point,hp)
    local npc=runtime.spawn_owned(type,point,state.mark)
    if not npc then
        state.failed=true
        return
    end
    if hp then
        npc:ModifyNPCStat("max_hp",tostring(hp))
        npc:SetHP(npc:GetMaxHP())
    end
    return {id=npc:GetID(),type=type,point=point}
end

local function remove(actor)
    local npc=live(actor)
    if npc then npc:Depop(false) end
end

local function clear()
    for _,actor in pairs(state.objectives) do remove(actor) end
    state.objectives={}
    state.holds={}
    state.hold_since=nil
    state.pulse_until=nil
    state.safe_point=nil
end

local function reset(message)
    announce(message)
    clear()
    remove(state.boss)
    eq.stop_timer(timer,state.guide)
    state=nil
end

local function expose()
    clear()
    state.shielded=false
    announce("The defenses are down. Strike now.")
end

local function job(kind)
    clear()
    local route=state.route
    state.shielded=true
    state.kind=kind
    local hitpoints=3900+1300*state.size
    if kind=="pulse" then
        state.safe_point=route.points[state.phase]
        state.pulse_until=os.time()+40
        state.objectives[1]=spawn(route.marker,state.safe_point)
        for i,p in ipairs(route.siphons) do
            state.objectives[i+1]=spawn(route.add,p,hitpoints)
        end
        announce("Defeat both siphons, then gather at the glowing marker before the pulse.")
    elseif kind=="hold" then
        for i,p in ipairs(route.points) do
            state.objectives[i]=spawn(route.posts[i],p)
        end
        announce("Two people must stand beside opposite controls. Target a control and say steady it.")
    else
        state.objectives[1]=spawn(route.marker,route.points[1])
        state.objectives[2]=spawn(route.add,route.add_point,hitpoints)
        announce("Draw the clockwork echo onto the marked grounding plate, then defeat it there.")
    end
end

local function completed(route,dz)
    return read("SELECT instance_id FROM hot_tier1_raid_events WHERE dz_uuid=? AND event_id=?",
        {dz:GetUUID(),route.event})
end

local function save()
    local route,dz=state.route,state.dz
    local db,stmt
    pcall(function()
        db=Database(Database.Default)
        stmt=db:prepare("CALL record_hot_tier1_raid_win(?,?,?,?,?,?)")
        stmt:execute({dz:GetID(),dz:GetUUID(),dz:GetInstanceID(),route.event,#state.winners,
            table.concat(state.winners,",")})
    end)
    if stmt then stmt:close() end
    if db then db:close() end
    local result=completed(route,dz)
    if result and tonumber(result[1])==dz:GetInstanceID() then
        reset("Victory is recorded. Say return when you are ready to leave.")
    end
end

local function begin(e,route,dz)
    if not within(e.other,route,dz) then
        e.other:Message(13,"Step into the fighting circle before starting the raid.")
        return
    end
    local cohort={}
    local count=0
    for c in eq.get_entity_list():GetClientList().entries do
        if within(c,route,dz) and admission.attends(c,route) then
            cohort[c:CharacterID()]=true
            count=count+1
        end
    end
    if count<3 then
        e.other:Message(13,"Gather at least three living eligible members in the fighting circle.")
        return
    end
    local prefix=dz:GetUUID()..":hot-tier-one:"
    for npc in eq.get_entity_list():GetNPCList().entries do
        local mark=npc:GetEntityVariable("dodh_raid:occurrence")
        if mark and mark:sub(1,#prefix)==prefix then npc:Depop(false) end
    end
    serial=serial+1
    local now=os.time()
    state={route=route,dz=dz,guide=e.self,cohort=cohort,size=count,phase=1,objectives={},
        deadline=now+720,mark=prefix..now..":"..serial}
    state.boss=spawn(route.boss,route.boss_point,42000+14000*count)
    if route.mode=="ritual" then job("pulse") else expose() end
    eq.set_timer(timer,1000,e.self)
end

function M.say(e,key)
    local route=data[key]
    if not runtime.actor(e.self,route.guide) then return end
    local dz=admission.scope(e.other,route)
    if not dz then return end
    local phrase=progression.words(e)
    if phrase=="return" then
        admission.return_to_contact(e.other,route)
        return
    end
    if route.tier_two then
        e.self:Say("Your assignment admitted you to the Grounds. Say return to go back to the expedition contact.")
        return
    end
    if state then
        if phrase=="reset the encounter" and not state.winners and dz:GetLeaderName()==e.other:GetName() then
            reset("The unfinished encounter has been reset.")
        else
            e.self:Say("The encounter is in progress.")
        end
        return
    end
    local result=completed(route,dz)
    if result==nil then
        e.self:Say("The expedition ledger is unavailable. Try again shortly.")
    elseif result then
        e.self:Say("This expedition has already won. Say return to leave.")
    elseif phrase=="begin the encounter" and dz:GetLeaderName()==e.other:GetName() then
        begin(e,route,dz)
    else
        e.self:Say("Gather your fighters nearby. The expedition leader may say begin the encounter.")
    end
end

function M.control(e)
    if not state or state.failed or state.winners or state.kind~="hold" or not state.shielded
        or not fighter(e.other) or progression.words(e)~="steady it" then return end
    for i,a in pairs(state.objectives) do
        local npc=live(a)
        if npc and npc:GetID()==e.self:GetID() and near(e.other,a.point,9) and npc:CheckLoS(e.other) then
            state.holds[i]=e.other:CharacterID()
            e.other:Message(15,"Stay beside this control until both are held together.")
            return
        end
    end
end

function M.damage(e)
    if not state or state.failed or state.winners or not fighter(runtime.owner(e.other)) then return -1 end
    local boss=live(state.boss)
    if boss and e.self:GetID()==boss:GetID() then
        if state.shielded then return -1 end
        if state.route.mode=="clock" and state.phase<=3 then
            local floor=math.floor(boss:GetMaxHP()*({75,45,25})[state.phase]/100)
            local gap=boss:GetHP()-floor
            if e.damage>=gap then
                job(state.phase<=2 and "hold" or "ground")
                return gap>0 and gap or -1
            end
        end
        return 0
    end
    for i,a in pairs(state.objectives) do
        if a.type==state.route.add and a.id==e.self:GetID() and live(a) then
            if state.kind=="ground" and not near(e.self,state.route.points[1],10) then
                return -1
            end
            return 0
        end
    end
    return -1
end

function M.death(e)
    if not state or state.failed or state.winners or not fighter(runtime.owner(e.other))
        or e.self:GetEntityVariable("dodh_raid:occurrence")~=state.mark then return end
    local id=e.killed_entity_id
    if not id or id==0 then return end
    for i,a in pairs(state.objectives) do
        if a.type==state.route.add and a.id==id and a.type==e.self:GetNPCTypeID() then
            state.objectives[i]=nil
            if state.kind=="ground" then
                if near(e.self,state.route.points[1],10) then
                    state.phase=state.phase+1
                    expose()
                else
                    job("ground")
                end
            end
            return
        end
    end
    if not state.boss or state.boss.id~=id or state.boss.type~=e.self:GetNPCTypeID() or state.shielded then return end
    local winners={}
    for c in eq.get_entity_list():GetClientList().entries do
        if fighter(c) and admission.attends(c,state.route) then winners[#winners+1]=c:CharacterID() end
    end
    if #winners==0 then
        reset("The expedition could not record a living eligible winner.")
        return
    end
    table.sort(winners)
    state.winners=winners
    state.boss=nil
    state.save_until=os.time()+30
    save()
end

local function hold(i)
    local id=state.holds[i]
    local post=state.objectives[i]
    if not id or not post then return end
    local c=eq.get_entity_list():GetClientByCharID(id)
    local npc=live(post)
    if npc and fighter(c) and near(c,post.point,9) and npc:CheckLoS(c) then return id end
    state.holds[i]=nil
end

local function pulse()
    local safe=false
    for c in eq.get_entity_list():GetClientList().entries do
        if fighter(c) then
            if near(c,state.safe_point,12) then
                safe=true
            else
                local boss=live(state.boss)
                if boss then c:Damage(boss,math.floor(c:GetMaxHP()*0.06),65535,28,false) end
            end
        end
    end
    if safe and not state.objectives[2] and not state.objectives[3] then
        state.phase=state.phase+1
        if state.phase>3 then expose() else job("pulse") end
    else
        announce("The seal reforms. Try this pulse again.")
        job("pulse")
    end
end

local function engage(actor)
    local npc=live(actor)
    if not npc then return end
    local target=npc:GetHateTop()
    if target and target.valid and not fighter(runtime.owner(target)) then
        npc:WipeHateList()
        local p=actor.point
        npc:GMMove(p[1],p[2],p[3],p[4],true)
    end
    if npc:IsEngaged() then return end
    for c in eq.get_entity_list():GetClientList().entries do
        if fighter(c) and near(c,actor.point,34) and npc:CheckLoS(c) then
            npc:AddToHateList(c,1)
            return
        end
    end
end

function M.timer(e)
    if not state or e.timer~=timer or not runtime.in_instance(state.dz)
        or e.self:GetID()~=state.guide:GetID() then return end
    local now=os.time()
    if state.winners then
        if now>=state.save_until then reset("The win could not be confirmed. Recheck the ledger.") else save() end
        return
    end
    if state.failed or now>=state.deadline then
        reset("The unfinished encounter reset.")
        return
    end
    local present=false
    for c in eq.get_entity_list():GetClientList().entries do
        if fighter(c) then present=true;break end
    end
    if not present then
        state.empty_since=state.empty_since or now
        if now-state.empty_since>=35 then reset("The empty encounter reset.") end
        return
    end
    state.empty_since=nil
    if state.pulse_until and now>=state.pulse_until then
        pulse()
    elseif state.shielded and state.kind=="hold" then
        local a,b=hold(1),hold(2)
        if a and b and a~=b then
            state.hold_since=state.hold_since or now
            if now-state.hold_since>=4 then
                state.phase=state.phase+1
                expose()
            end
        else
            state.hold_since=nil
        end
    end
    engage(state.boss)
    for _,actor in pairs(state.objectives) do
        if actor.type==state.route.add then engage(actor) end
    end
end

return M
