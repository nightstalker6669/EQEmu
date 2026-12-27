local contacts = {
    council = {npc=724047, spawn=142854},
    defense = {npc=724030, spawn=142760},
    arms = {npc=724105, spawn=143105},
    legend = {npc=724073, spawn=142979},
    engineer = {npc=724060, spawn=142919},
}

return {
    contacts=contacts,
    zone=724,
    language=25,
    records={56992, 56993, 56994, 56995, 56996},
    lessons={
        {task=304139001, giver="council", title="This Is Argath", book=66673, points=5,
            offer="survey the bastion", stops={
                {"defense","trace the muster lanes","Confirm the muster lanes"},
                {"council","file the survey","File the survey with the council"},
            }},
        {task=304139002, giver="defense", title="Shoring Up Defenses", book=66674, points=5,
            offer="check the watch", stops={
                {"council","confirm the shift register","Confirm the shift register"},
                {"defense","report the relief count","Report the relief count"},
            }},
        {task=304139003, giver="arms", title="Protect the Arms", book=66675, points=5,
            offer="organize the runners", stops={
                {"engineer","mark the spare runner route","Mark a secondary route with the engineer"},
                {"arms","confirm the runner route","Confirm the route with the arms watch"},
            }},
        {task=304139004, giver="council", title="The Riddle of Steel", book=66676, points=7,
            offer="read the maker marks", stops={
                {"engineer","compare the alloy marks","Compare the alloy marks"},
                {"council","record the sound batch","Record the verified batch"},
            }},
        {task=304139005, giver="council", title="Breaking Ballistae", book=66677, points=7,
            offer="isolate the winding gears", stops={
                {"arms","account for the spare lines","Account for the spare lines"},
                {"engineer","verify the empty release","Verify an empty release"},
                {"council","submit the isolation record","Submit the isolation record"},
            }},
        {task=304139006, giver="legend", title="Critical Mass", book=66678, points=7,
            offer="balance the supply lifts", stops={
                {"engineer","check the counterweight tally","Check the counterweight tally"},
                {"arms","confirm the empty staging area","Confirm the empty staging area"},
                {"legend","log the load limit","Log the load limit with the legend"},
            }},
    },
    missions={
        {task=304139007, giver="council", title="Reclaiming Argath", book=66679, points=12, version=31, template=921234,
            offer="request the relay recovery", entry="enter the relay recovery"},
        {task=304139008, giver="engineer", title="Illdaera's Vengeance", book=66680, points=12, version=32, template=921235,
            offer="request the cooling watch", entry="enter the cooling watch"},
    },
    raid={name="Argath: The Bastion Muster", zone=724, version=33, template=921236,
        victory="The Bastion Muster", event=304139009},
}
