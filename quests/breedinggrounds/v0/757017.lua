function event_say(e)
    if e.other.valid and e.message:lower():match("^hail") and
        e.other:IsTaskActivityActive(3040488, 1) then
        e.self:Say("You cleared the supply line? Good. I can reach the upper tunnels now. Tell Sukar where you found me.")
    end
end
