--!strict
-- DuelBoard: the big clock over a duel board, and keeping the two on it. Owner: MODES. The board itself is the map's.

local CollectionService = game:GetService("CollectionService")

local Duels = require("./Duels")
local Fighters = require("../Fight/Fighters")
local Place = require("../World/Place")

local CLOCK_TAG = "DuelClock"
local TOO_DEEP = 20 -- studs under the board

local DuelBoard = {}

local written: { [number]: string } = {}

function DuelBoard.write(board: number, text: string)
	if written[board] == text then
		return
	end
	written[board] = text
	for _, clock in CollectionService:GetTagged(CLOCK_TAG) do
		if clock:GetAttribute("Board") == board then
			local label = clock:FindFirstChild("Time", true)
			if label and label:IsA("TextLabel") then
				label.Text = text
			end
		end
	end
end

function DuelBoard.time(board: number, seconds: number)
	local whole = math.max(0, math.ceil(seconds))
	DuelBoard.write(board, string.format("%d:%02d", whole // 60, whole % 60))
end

-- Whoever gets out of the walls after all starts from their mark again.
function DuelBoard.keepOn(duel: Duels.Duel)
	for index, side in duel.Sides do
		local fighter = side.Fighter
		if fighter and fighter.Arena == `Duel{duel.Board}` and Fighters.get(fighter.Id) == fighter then
			local start = select(index, Place.duelStarts(duel.Board))
			if fighter.Root.Position.Y < start.Position.Y - TOO_DEEP then
				Fighters.place(fighter, start)
			end
		end
	end
end

return DuelBoard
