local admission=require("rof2_hot_tier2_admission")
local data=require("rof2_hot_tier2_data")
local runtime=require("rof2_dodh_raid_runtime")
local progression=require("rof2_por_progression")
local read=require("rof2_dodh_scene_receipts").read_one

local M={}
local state
local serial=0
local timer="hot_tier_two_encounter"

local function near(actor,point,radius)
    return (actor:GetX()-point[1])^2+(actor:GetY()-point[2])^2+(actor:GetZ()-point[3])^2<=radius^2
end

local function present(c,r,dz)
    if not c or not c.valid or c:GetGM() or c:GetHP()<=0 or not near(c,r.boss_point,r.radius) then return false end
    local assigned=runtime.scope(c,r)
    return assigned and assigned:GetUUID()==dz:GetUUID()
end

local function fighter(c)
    return present(c,state.r,state.dz) and state.cohort[c:CharacterID()]
end

local function say(message)
    state.guide:Say(message)
end

local function actor(ref)
    return ref and runtime.owned(state.mark,ref.id,ref.type)
end

local function add(kind,point,combat)
    local npc=runtime.spawn_owned(kind,point,state.mark)
    if not npc then state.failed=true;return end
    if combat then
        local hp=4200+1350*state.count
        npc:ModifyNPCStat("max_hp",tostring(hp))
        npc:SetHP(npc:GetMaxHP())
    end
    local ref={id=npc:GetID(),type=kind,point=point,combat=combat}
    return ref,npc
end

local function depop(ref)
    local n=actor(ref)
    if n then n:Depop(false) end
end

local function clear()
    for _,ref in pairs(state.targets) do depop(ref) end
    state.targets={}
    state.holds={}
    state.held_at=nil
    state.sequence_step=1
    state.warning_at=nil
end

local function reset(message)
    say(message)
    clear()
    depop(state.boss)
    eq.stop_timer(timer,state.guide)
    state=nil
end

local function win(r,dz)
    return read("SELECT 1 FROM hot_tier2_raid_events WHERE dz_uuid=? AND event_id=? AND instance_id=?",
        {dz:GetUUID(),r.event,dz:GetInstanceID()})
end

local function cache(r,dz)
    if not win(r,dz) then return end
    for npc in eq.get_entity_list():GetNPCList().entries do
        if npc.valid and npc:GetNPCTypeID()==r.cache then return end
    end
    for corpse in eq.get_entity_list():GetCorpseList().entries do
        if corpse.valid and corpse:IsNPCCorpse() and corpse:GetNPCTypeID()==r.cache then return end
    end
    local n=runtime.spawn_owned(r.cache,r.cache_point,dz:GetUUID())
    if n then
        for _=1,r.keys do n:AddItem(56722,1,false) end
    end
end

local function save()
    local r,dz=state.r,state.dz
    local db,stmt
    pcall(function()
        db=Database(Database.Default)
        stmt=db:prepare("CALL record_hot_tier2_raid_win(?,?,?,?,?,?)")
        stmt:execute({dz:GetID(),dz:GetUUID(),dz:GetInstanceID(),r.event,#state.winners,
            table.concat(state.winners,",")})
    end)
    if stmt then stmt:close() end
    if db then db:close() end
    if win(r,dz) then
        cache(r,dz)
        reset("Victory is recorded. Winners who still need a Rusty Gate Key may loot the cache. Say return when ready.")
    end
end

local function expose()
    clear()
    state.phase=state.phase+1
    state.shielded=false
    state.round_until=nil
    state.next_wave=os.time()+12
    say("The defenses are down. Strike now.")
end

local function hold_objective()
    clear()
    local r=state.r
    state.mode="hold"
    if r.mode=="grafts" then
        state.bound={1,2}
        say("At opposite junctions, two fighters must say brace the link and hold their positions together.")
    else
        local side=state.phase==1 and 1 or 2
        state.bound={side,3}
        say((side==1 and "Use the west capacitor" or "Use the east capacitor")..
            " while a second fighter holds the plate. Target your station and say brace the link.")
    end
    for i,point_id in ipairs(state.bound) do
        state.targets[i]=add(r.props[point_id],r.points[point_id],false)
    end
end

local function next_round()
    clear()
    local r=state.r
    state.shielded=true
    state.round_until=os.time()+math.max(45,65-(state.phase-1)*7)
    if r.mode=="grafts" or r.mode=="capacitors" then
        state.mode="pair"
        for i,p in ipairs(r.add_points) do state.targets[i]=add(r.adds[1],p,true) end
        say(r.mode=="grafts" and "Sever both living grafts to open the junctions."
            or "Defeat both sentries before the capacitor and plate become usable.")
    elseif r.mode=="echo" then
        state.mode="ground"
        state.target_point=r.points[state.phase]
        state.targets[1]=add(r.props[1],state.target_point,false)
        state.targets[2]=add(r.adds[1],r.add_points[1],true)
        say("Draw the wandering echo to the marked "..(state.phase==1 and "west" or "east")..
            " alcove. It takes damage only while within the mark.")
    else
        state.mode="sequence"
        state.sequence=state.phase==1 and {1,2,1} or {2,1,2}
        for i,p in ipairs(r.points) do state.targets[i]=add(r.props[i],p,false) end
        say(state.phase==1 and "Read pale, dusky, pale." or "Read dusky, pale, dusky.")
        say("Target each catalog in the stated order and say read the mark.")
    end
end

local function start(e,r,dz)
    if not present(e.other,r,dz) then
        e.other:Message(13,"Step within the encounter circle before beginning.")
        return
    end
    local cohort,count={},0
    for c in eq.get_entity_list():GetClientList().entries do
        if present(c,r,dz) and admission.attends(c,r) then
            cohort[c:CharacterID()]=true
            count=count+1
        end
    end
    if count<3 then e.other:Message(13,"Gather three living eligible fighters in the circle.");return end
    local prefix=dz:GetUUID()..":hot-tier-two:"
    for npc in eq.get_entity_list():GetNPCList().entries do
        local mark=npc:GetEntityVariable("dodh_raid:occurrence")
        if mark and mark:sub(1,#prefix)==prefix then npc:Depop(false) end
    end
    serial=serial+1
    local now=os.time()
    state={r=r,dz=dz,guide=e.self,cohort=cohort,count=count,phase=1,
        targets={},deadline=now+780,next_wave=now+12,mark=prefix..now..":"..serial}
    local ref,npc=add(r.boss,r.boss_point,false)
    state.boss=ref
    if npc then
        npc:ModifyNPCStat("max_hp",tostring(50000+15000*count))
        npc:SetHP(npc:GetMaxHP())
    end
    say("The challenge begins.")
    eq.set_timer(timer,1000,e.self)
end

function M.say(e,key)
    local r=data[key]
    if not runtime.actor(e.self,r.guide) then return end
    local dz=admission.scope(e.other,r)
    if not dz then return end
    local phrase=progression.words(e)
    if phrase=="return" then admission.return_to_contact(e.other,r);return end
    if r.upper then e.self:Say("You have reached the Upper House raid vestibule. Say return to leave.");return end
    if state then
        if phrase=="reset the encounter" and not state.winners and dz:GetLeaderName()==e.other:GetName() then
            reset("The unfinished attempt resets. No victory was awarded.")
        else e.self:Say("The challenge has already begun.") end
        return
    end
    local won=win(r,dz)
    if won then
        cache(r,dz)
        e.self:Say("This expedition has already won. Check the cache or say return.")
    elseif won==nil then e.self:Say("The encounter ledger is temporarily unavailable.")
    elseif phrase=="begin the encounter" and dz:GetLeaderName()==e.other:GetName() then start(e,r,dz)
    else e.self:Say("Gather the fighters within the circle. The expedition leader can say begin the encounter.") end
end

function M.control(e)
    if not state or state.failed or state.winners or not state.shielded or not fighter(e.other) then return end
    local phrase=progression.words(e)
    for i,ref in pairs(state.targets) do
        local npc=actor(ref)
        if npc and npc:GetID()==e.self:GetID() and near(e.other,ref.point,9) and npc:CheckLoS(e.other) then
            if state.mode=="hold" and phrase=="brace the link" then
                state.holds[i]=e.other:CharacterID()
                e.other:Message(15,"Keep your place while the other station connects.")
            elseif state.mode=="sequence" and phrase=="read the mark" then
                if i~=state.sequence[state.sequence_step] then
                    state.sequence_step=1
                    say("The order breaks. Start the displayed sequence again.")
                else
                    state.sequence_step=state.sequence_step+1
                    if state.sequence_step>#state.sequence then
                        clear()
                        state.mode="custodian"
                        state.targets[1]=add(state.r.adds[state.phase],state.r.add_points[state.phase],true)
                        say("Defeat the released page custodian before it rebinds the index.")
                    else
                        say("The mark holds. Read the next catalog.")
                    end
                end
            end
            return
        end
    end
end

function M.damage(e)
    if not state or state.failed or state.winners or not fighter(runtime.owner(e.other)) then return -1 end
    local boss=actor(state.boss)
    if boss and boss:GetID()==e.self:GetID() then
        if state.shielded then return -1 end
        local threshold=state.r.thresholds[state.phase]
        if threshold then
            local gap=boss:GetHP()-math.floor(boss:GetMaxHP()*threshold/100)
            if e.damage>=gap then
                next_round()
                return gap>0 and gap or -1
            end
        end
        return 0
    end
    for _,ref in pairs(state.targets) do
        if ref.combat and ref.id==e.self:GetID() and actor(ref) then
            if state.mode~="ground" or near(e.self,state.target_point,10) then return 0 end
            return -1
        end
    end
    return -1
end

function M.death(e)
    if not state or state.failed or state.winners or not fighter(runtime.owner(e.other)) or
        e.self:GetEntityVariable("dodh_raid:occurrence")~=state.mark then return end
    local id=e.killed_entity_id
    if not id or id==0 then return end
    for i,ref in pairs(state.targets) do
        if ref.combat and ref.id==id and ref.type==e.self:GetNPCTypeID() then
            state.targets[i]=nil
            if state.mode=="ground" then
                if near(e.self,state.target_point,10) then expose() else next_round() end
            elseif state.mode=="custodian" then expose()
            elseif not next(state.targets) then hold_objective() end
            return
        end
    end
    if not state.boss or state.shielded or state.boss.id~=id or state.boss.type~=e.self:GetNPCTypeID() then return end
    local winners={}
    for c in eq.get_entity_list():GetClientList().entries do
        if fighter(c) and admission.attends(c,state.r) then winners[#winners+1]=c:CharacterID() end
    end
    if #winners==0 then reset("No eligible fighter remained to record the victory.");return end
    table.sort(winners)
    state.boss=nil
    state.winners=winners
    state.save_until=os.time()+30
    save()
end

local function holding(i)
    local id,ref=state.holds[i],state.targets[i]
    if not id or not ref then return end
    local c=eq.get_entity_list():GetClientByCharID(id)
    local n=actor(ref)
    if n and fighter(c) and near(c,ref.point,9) and n:CheckLoS(c) then return id end
    state.holds[i]=nil
end

local function engage(ref)
    local n=actor(ref)
    if not n then return end
    local target=n:GetHateTop()
    if target and target.valid and not fighter(runtime.owner(target)) then
        n:WipeHateList()
        local p=ref.point
        n:GMMove(p[1],p[2],p[3],p[4],true)
    end
    if n:IsEngaged() then return end
    local closest,distance
    for c in eq.get_entity_list():GetClientList().entries do
        if fighter(c) and near(c,ref.point,36) and n:CheckLoS(c) then
            local d=(c:GetX()-n:GetX())^2+(c:GetY()-n:GetY())^2
            if not distance or d<distance then closest,distance=c,d end
        end
    end
    if closest then n:AddToHateList(closest,1) end
end

local function basin_wave(now)
    if state.r.mode~="echo" or state.shielded then return end
    if not state.warning_at and now>=state.next_wave then
        state.wave_side=-(state.wave_side or 1)
        state.warning_at=now+6
        say(state.wave_side<0 and "A wave builds in the west half. Step east." or
            "A wave builds in the east half. Step west.")
    elseif state.warning_at and now>=state.warning_at then
        local boss=actor(state.boss)
        if boss then
            for c in eq.get_entity_list():GetClientList().entries do
                if fighter(c) and (c:GetX()-state.r.boss_point[1])*state.wave_side>=0 then
                    c:Damage(boss,math.floor(c:GetMaxHP()*0.04),65535,28,false)
                end
            end
        end
        state.warning_at=nil
        state.next_wave=now+15
    end
end

function M.timer(e)
    if not state or e.timer~=timer or not runtime.in_instance(state.dz) or e.self:GetID()~=state.guide:GetID() then return end
    local now=os.time()
    if state.winners then
        if now>=state.save_until then reset("The victory could not be confirmed. Check the ledger.") else save() end
        return
    end
    if state.failed or now>=state.deadline then reset("The unfinished challenge has reset.");return end
    local alive=false
    for c in eq.get_entity_list():GetClientList().entries do if fighter(c) then alive=true;break end end
    if not alive then
        state.empty_since=state.empty_since or now
        if now-state.empty_since>=35 then reset("The empty encounter has reset.") end
        return
    end
    state.empty_since=nil
    if state.round_until and now>=state.round_until then
        say("The link closes. This round starts over.")
        next_round()
    elseif state.shielded and state.mode=="hold" then
        local a,b=holding(1),holding(2)
        if a and b and a~=b then
            state.held_at=state.held_at or now
            if now-state.held_at>=4 then expose() end
        else state.held_at=nil end
    end
    basin_wave(now)
    engage(state.boss)
    for _,ref in pairs(state.targets) do if ref.combat then engage(ref) end end
end

return M
