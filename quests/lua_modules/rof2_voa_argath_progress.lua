local data = require("rof2_voa_argath_data")
local read = require("rof2_dodh_scene_receipts").read_one
local public = require("rof2_por_progression")
local M = {}

local function has(mask, index)
    return math.floor(mask / 2^(index-1)) % 2 == 1
end

local function valid(client)
    return client and client.valid and not client:GetGM()
end

function M.earned(client)
    if not valid(client) then return end
    local row = read([[
        SELECT
            (SELECT COALESCE(BIT_OR(1 << (t.task_id - ?)),0)
             FROM completed_shared_tasks t
             JOIN completed_shared_task_members m ON m.shared_task_id=t.id
             WHERE m.character_id=? AND t.task_id BETWEEN ? AND ?
                 AND t.completion_time>=t.accepted_time AND t.completion_time>0),
            (SELECT COALESCE(BIT_OR(1 << (taskid - ?)),0) FROM completed_tasks
             WHERE charid=? AND activityid=-1 AND completedtime>0 AND taskid BETWEEN ? AND ?),
            (SELECT points FROM voa_argath_study WHERE character_id=?)
    ]], {data.missions[1].task, client:CharacterID(), data.missions[1].task, data.missions[2].task,
        data.lessons[1].task, client:CharacterID(), data.lessons[1].task, data.lessons[6].task,client:CharacterID()})
    if not row then return end
    local state = {solo=tonumber(row[2]), shared=tonumber(row[1]), points=0, studied=tonumber(row[3]) or 0}
    if not state.solo or not state.shared then return end
    for i, lesson in ipairs(data.lessons) do
        if has(state.solo,i) then state.points=state.points+lesson.points end
    end
    for i, mission in ipairs(data.missions) do
        if has(state.shared,i) then state.points=state.points+mission.points end
    end
    return state
end

function M.study(client, book)
    local state = M.earned(client)
    if not state then return false end
    local owned = false
    for i, lesson in ipairs(data.lessons) do
        if book==lesson.book and has(state.solo,i) then owned=true end
    end
    for i, mission in ipairs(data.missions) do
        if book==mission.book and has(state.shared,i) then owned=true end
    end
    if not owned then return false end
    local current=client:GetLanguageSkill(data.language)
    local db, statement
    local ok=pcall(function()
        db=Database(Database.Default)
        statement=db:prepare([[INSERT INTO voa_argath_study (character_id,points)
            VALUES (?,?) ON DUPLICATE KEY UPDATE points=GREATEST(points,VALUES(points))]])
        statement:execute({client:CharacterID(),state.points})
    end)
    if statement then statement:close() end
    if db then db:close() end
    if not ok then return false end
    local saved=read("SELECT points FROM voa_argath_study WHERE character_id=?",{client:CharacterID()})
    if not saved or tonumber(saved[1])<state.points then return false end
    if state.points>current then client:SetLanguageSkill(data.language,state.points) end
    local actual=client:GetLanguageSkill(data.language)
    for _,threshold in ipairs({{25,1900045},{50,1900046}}) do
        local points,id=threshold[1],threshold[2]
        if state.points>=points and actual>=points and not client:HasCompletedAchievement(id) then
            client:SetAchievementProgress(id,1,id,1,false)
        end
    end
    return true
end

function M.can_request_mission(client, state, index)
    return state and state.solo==63 and state.points>=10 and state.studied>=10 and
        client:GetLanguageSkill(data.language)>=10 and
        (index==1 or has(state.shared,1))
end

function M.can_request_raid(client,state)
    return M.can_request_mission(client,state,2) and state.shared==3
end

function M.public_say(e,key)
    local npc,client=e.self,e.other
    local contact=data.contacts[key]
    if not valid(client) or not public.public(npc,data.zone,contact.npc,contact.spawn) then return end
    local state = M.earned(client)
    if not state then return end
    local word=public.words(e)
    for i,lesson in ipairs(data.lessons) do
        if client:IsTaskActive(lesson.task) then
            for j,stop in ipairs(lesson.stops) do
                if stop[1]==key and client:IsTaskActivityActive(lesson.task,j-1) then
                    if word==stop[2] then
                        client:UpdateTaskActivity(lesson.task,j-1,1)
                        return
                    elseif word=="hail" then
                        npc:Say("We are ready to "..eq.say_link(stop[2])..".")
                        return
                    end
                end
            end
        elseif lesson.giver==key and not has(state.solo,i)
            and state.solo % 2^(i-1)==2^(i-1)-1 then
            if word==lesson.offer then
                eq.task_selector({lesson.task})
                return
            elseif word=="hail" then
                npc:Say("We need someone to "..eq.say_link(lesson.offer)..".")
                return
            end
        end
    end
    for i,mission in ipairs(data.missions) do
        if mission.giver==key then
            if word==mission.offer then
                if M.can_request_mission(client,state,i) then eq.task_selector({mission.task})
                else client:Message(13,"Finish the council assignments and study your earned books first.") end
                return
            elseif word==mission.entry then
                if client:GetSharedTaskInstanceID(mission.task,data.zone,mission.version)>0 then
                    client:MovePCDynamicZone(data.zone,mission.version,false)
                else client:Message(13,"This door opens only for someone assigned to the mission.") end
                return
            elseif word=="hail" then
                npc:Say("You can "..eq.say_link(mission.offer).." or "..eq.say_link(mission.entry)..".")
            end
        end
    end
    if key~="council" then return end
    if word=="organize the muster" then
        local raid=client:GetRaid()
        if M.can_request_raid(client,state) and raid.valid and raid:IsLeader(client)
            and not client:GetExpedition().valid then
            client:CreateExpeditionFromTemplate(data.raid.template)
        else client:Message(13,"The raid leader needs the completed council and mission assignments, studied Alaran, and a free expedition slot.") end
    elseif word=="join the muster" then
        local dz=client:GetExpedition()
        if dz.valid and dz:GetName()==data.raid.name and dz:GetZoneID()==data.zone
            and dz:GetZoneVersion()==data.raid.version and dz:GetInstanceID()>0 then
            client:MovePCDynamicZone(data.zone,data.raid.version,false)
        else client:Message(13,"You need an assignment to the Bastion Muster.") end
    elseif word=="hail" then
        npc:Say("Ask to "..eq.say_link("organize the muster").." or "..eq.say_link("join the muster")..".")
    end
end

return M
