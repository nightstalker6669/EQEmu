local progression = require("chapterhouse_progression")
function event_say(e) progression.contact(e, 760079) end
function event_task_accepted(e) progression.accepted(e) end
