function event_say(e)
    if not e.other.valid or not e.message:lower():match("^hail") then
        return
    end
    if e.other:IsTaskActivityActive(3040490, 0) then
        e.self:Say("We moved the clutch and left a shell where the predators have been hunting. Check that shelf and drive off anything stalking the nests.")
    elseif e.other:IsTaskActivityActive(3040490, 3) then
        e.self:Say("Then we know where they are hunting. Tell Sukar to keep his crew away from that shelf.")
    end
end
