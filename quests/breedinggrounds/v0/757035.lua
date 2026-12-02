function event_say(e)
    if e.other.valid and e.message:lower():match("^hail") and
        e.other:IsTaskActivityActive(3040489, 0) then
        e.self:Say("Stay on the dry shelves. First take a bearing on the lower ledge, then make a second sighting beyond the bend. Take both bearings to Sukar.")
    end
end
