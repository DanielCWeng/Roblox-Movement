--!strict
--[[
	Labels: the small tags on a skill button. Only exceptions are labelled: a move without a tag can be blocked, doesn't
	reach the floor and ends your string. Text is what the button shows; Hint is for the move list.
]]

return {
	["BREAKS BLOCK"] = "A block doesn't help. A parry does.",
	["CAN'T BLOCK"] = "Dodge it or interrupt it.",
	["HITS FLOOR"] = "Also hits people who are down, once per fall.",
	["ARMOUR"] = "Small hits won't stop it.",
	["COUNTER"] = "Does nothing unless you are hit while it is up.",
	["LOOK AWAY"] = "Only holds whoever is looking. Turn your view away in time.",
	["TIMED"] = "Press again on the flash.",
	["TARGET"] = "Needs somebody in your sights.",
	["KEEPS M1"] = "Holds them until your next punch: three more, then another skill.",
	["SETS M1 TO 3"] = "Your next punch is the third.",
	["JUMP IT"] = "Runs along the floor.",
	["USE TWICE"] = "Press again for the second half.",
	["USE 3 TIMES"] = "Press again, up to three times.",
	["USES 2 AND 3"] = "Starts the cooldown of skills 2 and 3 as well.",
	["USES R"] = "Press R during the wind-up.",
	["AFTER A HIT"] = "Much better right after you hit somebody.",
	["THROWS IF IT MISSES"] = "Nobody in reach? It is thrown instead.",
	["FROM BEHIND +5"] = "Five more damage from behind.",
	["FROM BEHIND +7"] = "Seven more damage from behind.",
	["BREAKS WALLS"] = "What stands in the way doesn't, afterwards.",
	["WALL +6"] = "Six more damage if they hit a wall.",
	["THROUGH BOARDS +7"] = "Seven more through your own Folding Boards.",
	["SHOW MOVE"] = "Counts for the rounds of the show.",
	["BOUNCES"] = "Comes back off walls.",
	["HOLD"] = "Hold the button.",
	["WATCH THE SIGN"] = "A tower: block it. If it turns into a horse, step in.",
	["COMES BACK"] = "If it misses, anybody can pick it up and throw it.",
	["HOLD FOR MORE"] = "Keep the button down and it becomes the big version.",
	["TIRES BLOCKS"] = "A block that has been up for a while breaks. A fresh one holds.",
	["SHUFFLES"] = "For a few seconds their skills lie on each other's buttons.",
}
