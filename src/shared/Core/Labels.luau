--!strict
--[[
	Labels: the small tags on a skill button. Only exceptions are labelled: a move without a tag can be blocked, doesn't
	reach the floor and ends your string. Text is what the button shows; Hint is for the move list.
]]

return {
	["BREAKS BLOCK"] = "This breaks your opponent's block, so they have to dodge.",
	["CAN'T BLOCK"] = "Your opponent can't block this. They have to dodge it or hit you first.",
	["HITS FLOOR"] = "This also hits opponents who are lying on the floor, but only once each time they fall.",
	["ARMOUR"] = "You can take a hit or two during this move without being stopped.",
	["COUNTER"] = "This only does something if an opponent hits you while it is active.",
	["LOOK AWAY"] = "This only works on opponents who are looking at you. They can turn their camera away.",
	["TIMED"] = "Press the button again at the right moment to get a stronger move.",
	["TARGET"] = "You have to look at an opponent to use this.",
	["KEEPS M1"] = "Your opponent is still stunned afterwards, so you can punch three more times and then use another skill.",
	["SETS M1 TO 3"] = "After this hit, your next punch counts as your third one.",
	["JUMP IT"] = "This runs along the floor, so your opponent can jump over it.",
	["USE TWICE"] = "Press the button again to use the second part of the move.",
	["USE 3 TIMES"] = "You can press the button again, up to three times in all.",
	["USES 2 AND 3"] = "Skills 2 and 3 both go on cooldown.",
	["USES R"] = "Press R while you are winding up.",
	["AFTER A HIT"] = "This works much faster right after you have hit an opponent.",
	["THROWS IF IT MISSES"] = "If nobody is close enough to grab, you throw it instead.",
	["FROM BEHIND +5"] = "This does 5 more damage if you hit your opponent from behind.",
	["FROM BEHIND +7"] = "This does 7 more damage if you hit your opponent from behind.",
	["BREAKS WALLS"] = "This breaks walls and other things that stand in the way.",
	["WALL +6"] = "This does 6 more damage if your opponent hits a wall.",
	["THROUGH BOARDS +7"] = "This does 7 more damage if you go through your own Folding Boards.",
	["SHOW MOVE"] = "Landing this counts towards winning a round of your show.",
	["BOUNCES"] = "This bounces off walls.",
	["HOLD"] = "Hold the button down to use this move.",
	["WATCH THE SIGN"] = "Your opponent can block this while the sign shows a tower. If it turns into a horse, they have to step towards you.",
	["COMES BACK"] = "If this misses, anybody can pick it up and throw it.",
	["HOLD FOR MORE"] = "Hold the button down to get the bigger version of this move.",
	["TIRES BLOCKS"] = "This breaks a block that has been up for a while. A fresh block holds.",
	["SHUFFLES"] = "Your opponent's skills change places for a few seconds.",
}
