local progress = require("rof2_voa_argath_progress")
function event_item_click_cast(e)
    local book=e.self:GetID()
    if book<66673 or book>66680 then return 0 end
    if progress.study(e.owner,book) then
        e.owner:Message(15,"The notes make more sense now that you have done the work.")
    else
        e.owner:Message(13,"You need to complete the assignment before you can apply these notes.")
    end
    return 1
end
