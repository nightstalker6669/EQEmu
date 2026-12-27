local data = require("rof2_voa_argath_data")
local runtime = require("rof2_dodh_raid_runtime")
local record = require("rof2_voa_argath_record")
local words = require("rof2_por_progression").words
local M = {}

local scenes = {
    [31]={guide=304139100, spawn=304139300, types={304139101,304139102},
        pads={{-225,-9,11.3,0},{-213,-5,11.3,0}}, first="arm the relay",
        last="verify the returned signal", task=data.missions[1].task},
    [32]={guide=304139110, spawn=304139310, types={304139111,304139112},
        pads={{-185.375,368,-273.6,0},{-193.375,360,-273.2,0}}, first="balance the cooling flow",
        last="log the stable pressure", sequential=true, task=data.missions[2].task},
    [33]={guide=304139120, spawn=304139320, types={304139121,304139122,304139123},
        pads={{-544.25,-737.125,-407.6,0},{-520.25,-737.125,-407.6,0},{-532.25,-729.125,-407.6,0}},
        first="sound the muster", last="claim your record"},
}
local state
local timer="argath_scene"
local function scene()
    if eq.get_zone_id()~=data.zone or eq.get_zone_instance_id()==0 then return end
    return scenes[eq.get_zone_instance_version()]
end

local function distance(a,b)
    local x,y,z=a:GetX()-b:GetX(),a:GetY()-b:GetY(),a:GetZ()-b:GetZ()
    return x*x+y*y+z*z
end

local function on_mark(c,point)
    local x,y,z=c:GetX()-point[1],c:GetY()-point[2],c:GetZ()-point[3]
    return x*x+y*y+z*z<=36
end

local function member(c,s)
    if not c or not c.valid or c:GetGM() then return end
    if s.task then
        return c:GetSharedTaskInstanceID(s.task,data.zone,eq.get_zone_instance_version())==eq.get_zone_instance_id()
    end
    return runtime.scope(c,data.raid)
end

local function near(c,n)
    return c:GetHP()>0 and distance(c,n)<=36*36
end

local function roster(s,n)
    local ids={}
    for c in eq.get_entity_list():GetClientList().entries do
        if member(c,s) and near(c,n) then ids[c:CharacterID()]=true end
    end
    return ids
end

local function close(n)
    if state then
        for id,npc_type in pairs(state.actors) do
            local npc=runtime.owned(state.mark,id,npc_type)
            if npc then npc:Depop(false) end
        end
    end
    eq.stop_timer(timer,n)
    state=nil
end

local function spawn(index)
    local s=state.scene
    local npc=runtime.spawn_owned(s.types[index],s.pads[index],state.mark)
    if not npc then return false end
    npc:SetSpecialAbility(21,1)
    state.actors[npc:GetID()]=s.types[index]
    for c in eq.get_entity_list():GetClientList().entries do
        if state.cohort[c:CharacterID()] and member(c,s) and near(c,state.guide) then
            npc:AddToHateList(c,10,0)
            break
        end
    end
    return true
end

function M.say(e)
    local s=scene()
    local n,c=e.self,e.other
    if not s or not runtime.actor(n,{npc=s.guide,spawn=s.spawn}) or not c or not c.valid or not near(c,n) then return end
    local word=words(e)
    if word=="return to argath" then
        c:MovePC(data.zone,-217,-9,14,0)
        return
    end
    if not member(c,s) then
        if word=="hail" then n:Say("You can "..eq.say_link("return to argath")..".") end
        return
    end
    local dz=not s.task and c:GetExpedition()
    if not s.task and record.won(dz) then
        if word==s.last then
            record.restore_lockout(dz)
            if record.claim(c,dz) then c:Message(15,"Click your Record here while the victory is fresh.")
            else c:Message(13,"This claim requires your own combat victory and room to receive its Record.") end
        elseif word=="hail" then n:Say("You may "..eq.say_link(s.last).." or "..eq.say_link("return to argath")..".") end
        return
    end
    if not s.task and state and state.scene==s and state.kills==2 and not state.boss_spawned then
        local mark=word=="hold west mark" and 1 or word=="hold east mark" and 2 or nil
        if mark and state.cohort[c:CharacterID()] and on_mark(c,s.pads[mark]) then
            state.marks[mark]=c:CharacterID()
            n:Say(mark==1 and "West mark held." or "East mark held.")
            return
        end
    end
    if word=="hail" then
        n:Say("When ready, ask to "..eq.say_link(s.first).." or "..eq.say_link("return to argath")..".")
        if s.task then n:Say("After the attackers fall, "..eq.say_link(s.last)..".") end
        return
    end
    if s.task and word==s.last and c:IsTaskActivityActive(s.task,2) then
        c:UpdateTaskActivity(s.task,2,1)
        return
    end
    if word~=s.first or state then return end
    if s.task then
        if c:IsTaskActivityActive(s.task,0) then
            c:UpdateTaskActivity(s.task,0,1)
            n:Say("The settings are entered. When your journal advances, say "..eq.say_link(s.first).." again.")
            return
        end
        if not c:IsTaskActivityActive(s.task,1) then return end
    elseif not c:GetRaid().valid or not c:GetRaid():IsLeader(c) or record.won(dz)==nil then
        return
    end
    local cohort=roster(s,n)
    local count=0
    for _ in pairs(cohort) do count=count+1 end
    if count<3 or count>(s.task and 6 or 54) then return end
    state={scene=s, guide=n, cohort=cohort, dz=dz, actors={}, marks={}, kills=0,
        mark="argath:"..eq.get_zone_instance_id()..":"..os.time(), until_time=os.time()+360}
    if not spawn(1) or (not s.sequential and not spawn(2)) then close(n) return end
    eq.set_timer(timer,2000,n)
    if s.sequential then
        n:Say("The first saboteur is at the intake. The pressure runner will emerge after the intake clears.")
    elseif s.task then
        n:Say("Cut both loose ends of the relay within 30 seconds of each other.")
    else
        n:Say("The two signal crews are exposed. Break their line before the overseer arrives.")
    end
end

function M.death(e)
    if not state then return end
    local id=tonumber(e.killed_entity_id)
    local actor=e.self
    local s=state.scene
    if not id or state.actors[id]~=actor:GetNPCTypeID()
        or actor:GetEntityVariable("dodh_raid:occurrence")~=state.mark then return end
    local client=runtime.owner(e.other)
    if not member(client,s) or not state.cohort[client:CharacterID()] then return end
    state.actors[id]=nil
    state.kills=state.kills+1
    if s.task then
        if state.kills==1 then
            if s.sequential then
                if not spawn(2) then close(state.guide) end
            else
                state.pair_deadline=os.time()+30
            end
        elseif not state.pair_deadline or os.time()<=state.pair_deadline then
            client:UpdateTaskActivity(s.task,1,1)
            close(state.guide)
        else
            close(state.guide)
        end
        return
    end
    if state.kills==2 then
        state.guide:Say("Two people must take the fallen crews' positions. Say hold west mark and hold east mark from their respective posts.")
    elseif state.kills==3 then
        local winners,candidates={},roster(s,state.guide)
        for char in pairs(candidates) do if state.cohort[char] then winners[#winners+1]=char end end
        table.sort(winners)
        if record.commit(state.dz,winners) then
            record.restore_lockout(state.dz)
            for _,char in ipairs(winners) do
                local c=eq.get_entity_list():GetClientByCharID(char)
                if member(c,s) then record.claim(c,state.dz) end
            end
            state.guide:Say("The muster is won. Claim your Record and read it before you leave.")
        else
            state.guide:Say("The muster could not be recorded. Regroup and try again.")
        end
        close(state.guide)
    end
end

function M.timer(e)
    if e.timer~=timer or not state then return end
    local s=state.scene
    if os.time()>=state.until_time or not next(roster(s,state.guide)) or
        (state.pair_deadline and os.time()>state.pair_deadline) then
        state.guide:Say("Regroup at the marshal and start again.")
        close(e.self)
        return
    end
    local west,east=state.marks[1],state.marks[2]
    if s.task or not west or not east or west==east or state.boss_spawned then return end
    local list=eq.get_entity_list()
    local a,b=list:GetClientByCharID(west),list:GetClientByCharID(east)
    if member(a,s) and member(b,s) and near(a,state.guide) and near(b,state.guide) and
        on_mark(a,s.pads[1]) and on_mark(b,s.pads[2]) then
        state.boss_spawned=spawn(3)
        if state.boss_spawned then state.guide:Say("Both posts answered. The overseer is entering the field.")
        else close(e.self) end
    end
end

return M
