--[[
	A first check that no character is far stronger on paper. It compares how much each skill set can do per second of
	cooldown, times how long the character survives. Real balance comes from simulated fights
	(tests/stress/fights); this only catches a number that got out of hand.

	Damage alone says little about a pull or a dodge, so those moves have a worth here, in damage, that somebody judged:
	what the move usually leads to, not what it does.
]]

local Roster = require("../Roster")

local WORTH = {
	Gotham = { EnPassant = 14, CounterGambit = 12, Takeback = 2 },
	Witty = { PawnStorm = 11, TractorBeam = 11, LoyalKnight = 17, Bonjour = 6 },
	Magnus = { Trade = 11, KingWalk = 15, Squeeze = 13, MatterOfPrinciple = 6 },
	Hikaru = { Takes = 12, Premove = 6 },
	Fischer = { TheQueen = 15, BackRoom = 9, SwapPiece = 1.5, BestByTest = 11 },
	Niemann = { FlickedPawn = 10, FoldingBoards = 12, SpeaksForItself = 12, GrandEntrance = 14, NoComment = 8 },
	Polgar = { Hook = 11 },
	Tal = { SmallPresent = 8, Vanish = 9, Stare = 11, ComeBack = 8 },
	Gukesh = { LongLine = 10, FiveDeep = 13, KingGoes = 12, EyesClosed = 10, ThreeAhead = 11 },
	Botez = { SoundCheck = 11, Clap = 2 },
	Anna = { TwoKnights = 8, MilkBreak = 9, HopOn = 3 }, -- a jump is enough against her knights
	Pigeon = { KnockThemOver = 13, Mess = 11, TakeOff = 11, Strut = 6 },
}
-- Passives and speed, as a share on top, set by what 198 fights of tests/stress/fights said on 31-12. Magnus pays for his health:
-- slower on foot, slower fists, bigger body. Fischer has a second set of skills behind every swap.
local EXTRA = {
	Gotham = 0.03,
	Witty = 0.18,
	Magnus = -0.08,
	Hikaru = 0.16,
	Fischer = 0.22,
	Niemann = 0.05,
	Polgar = 0.06,
	Tal = 0.07,
	Gukesh = 0.03,
	Botez = 0.08,
	Anna = -0.05,
	Pigeon = 0.07,
}

local ALLOWED = 0.12

return function(T)
	T.describe("Balance on paper", function()
		T.it(`everybody is within {ALLOWED * 100}% of the middle`, function()
			local power, sum, count = {}, 0, 0
			for id, character in Roster.All do
				local perSecond = 0
				for _, name in
					{
						character.Slots[1],
						character.Slots[2],
						character.Slots[3],
						character.Slots[4],
						character.Special,
					}
				do
					local move = character.Moves[name]
					perSecond += (WORTH[id][name] or Roster.damage(move)) / move.Cooldown
				end
				local string = 0
				for _, hit in Roster.string(character) do
					string += hit.Damage
				end
				-- About one full string every four seconds of fighting.
				power[id] = (perSecond + string / 4) * character.Health / 100 * (1 + EXTRA[id])
				sum += power[id]
				count += 1
			end
			local middle, lines, bad = sum / count, {}, false
			for id, value in power do
				table.insert(lines, string.format("%s %+.0f%%", id, (value / middle - 1) * 100))
				bad = bad or math.abs(value / middle - 1) > ALLOWED
			end
			table.sort(lines)
			T.falsy(bad, table.concat(lines, ", "))
			print("Balance on paper: " .. table.concat(lines, ", "))
		end)
		T.it("no single skill does more than a third of a life outside a scene", function()
			for id, character in Roster.All do
				for name, move in character.Moves do
					T.truthy(Roster.damage(move) <= 34, `{id}.{name}: {Roster.damage(move)}`)
				end
			end
		end)
	end)
end
