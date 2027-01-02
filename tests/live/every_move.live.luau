--[[
	Every button of every character at a real keyboard, normal and awakened, on the ground and in the air: the button says
	what comes, the screen shows it (pose, effect, parts), it is heard, and it hits whoever it should.
	One character only:  lune run tests/live/run every_move Niemann
	With MOVES=all in front it also prints what came of every press.
]]
local process = require("@lune/process")
local Keyboard = require("./Keyboard")
local IDS = require("../Roster").Ids

local JUMP = 6 -- studs: about the top of a jump
local NEAREST, FARTHEST = 5, 14 -- studs to the victim, by how far the move reaches
local MOST = 6 -- seconds that one press is watched
local NEEDS_A_CAST = "Takeback" -- the kind that has nothing to do when nothing is running
-- Pressed where they don't do what the check looks for, and why that is right.
local HARMLESS: { [string]: string } = {
	MindGame = "whoever just stands there has read it",
	WebOfThreats = "it takes who moves",
	TwoKnights = "whoever stays in front of her is where it can't reach",
	ThreeAhead = "whoever does nothing has answered it",
	EverybodysThree = "whoever does nothing has answered it",
	LoyalKnight = "the first press only calls it; it is sent with the next",
	Vanish = "he goes to the piece that an earlier button has given away, wherever it lies",
}
local print = print

return function(T)
	local kb: any

	local function keyboard(): any
		kb = kb or Keyboard.new({ ping = 0.05, fps = 20, title = false })
		return kb
	end

	-- What is wrong with one press; nothing if it is as it should be.
	local function look(deed: any, wanted: string, high: boolean): string?
		local class = kb:server("Shared.Core.MoveClass")
		local own = kb:fighter().Character
		if deed.Says ~= wanted and deed.Button ~= "M1" then
			return `the button says {deed.Says} instead of {wanted}`
		elseif high and #deed.Started == 0 and deed.Refused[1] == "Airborne" then
			return nil -- and the interface says so
		elseif own.Moves[wanted] and own.Moves[wanted].Kind == NEEDS_A_CAST and deed.Refused[1] == "NotNow" then
			return nil
		elseif #deed.Started == 0 then
			return `the server began nothing ({table.concat(deed.Refused, ", ")})`
		end
		local id = deed.Started[1]
		local move = own.Moves[id] or kb:server("Shared.Characters").move(own.Id, id)
		if deed.Button ~= "M1" and class.cooldownKey(own, id) ~= wanted then
			return `the server began {id} instead of {wanted}`
		elseif not table.find(deed.Seen, id) then
			return `{id} is not seen on the screen`
		elseif #deed.Poses == 0 then
			return `{id} has no pose`
		elseif #deed.Effects == 0 and deed.Drawn <= 0 then
			return `{id} draws nothing`
		elseif #deed.Sounds == 0 then
			return `{id} is silent`
		elseif (move.Hit or move.Hits) and deed.Damage <= 0 and not HARMLESS[id] then
			return `{id} hurts nobody`
		end
		return nil
	end

	local function check(id: string, awakened: boolean, high: boolean)
		keyboard():become(id, "Dummy", 6)
		if awakened then
			kb:run(kb:server("Fight.Awakenings").give, kb:fighter(), 20)
		end
		kb:wait(0.2)
		local fighter = kb:fighter()
		local reach, characters = kb:server("Shared.Core.MoveReach"), kb:server("Shared.Characters")
		local wrong = {}
		for _, button in Keyboard.Buttons do
			local index = tonumber(string.match(button, "^Skill(%d)$"))
			local wanted = if index then fighter.Slots[index] elseif button == "Special" then fighter.Special else "M1_1"
			local move = characters.move(id, wanted)
			if high and move.Air then
				move = characters.move(id, move.Air)
			end
			kb:again(math.clamp(reach.of(move) * 0.6, NEAREST, FARTHEST), if high then JUMP else nil)
			local budget = kb:server("Body.MoveBudget")
			local corrected = budget.Corrections
			local deed = kb:press(button, MOST)
			if process.env.MOVES == "all" then
				print("    " .. Keyboard.text(deed))
			end
			local problem = look(deed, wanted, high)
				or (budget.Corrections > corrected and `{deed.Started[1]} is taken for cheating and put back`)
			if problem then
				table.insert(wrong, `{button}: {problem}`)
			end
		end
		T.eq(table.concat(wrong, "\n       "), "")
	end

	T.describe("every move", function()
		for _, id in IDS do
			for _, awakened in { true, false } do
				for _, high in { false, true } do
					local name = `{id}, {if awakened then "awakened" else "normal"}, {if high
						then "in the air"
						else "on the ground"}`
					T.it(name, function()
						check(id, awakened, high)
					end)
				end
			end
		end
		T.it("nothing went wrong on the way with anybody", function()
			T.eq(if kb then kb:problems() else "", "")
		end)
	end)
end
