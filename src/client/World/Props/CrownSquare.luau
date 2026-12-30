--!strict
-- CrownSquare: the square of the Board under whoever wears the Paper Crown glows, so that everybody knows where to go.
-- Owner: MAP.

local Players = game:GetService("Players")

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Bodies = require("../../Bodies")
local ClientState = require("../../Modes/ClientState")
local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")

local BOARD = Config.Place.Board
local HALF = BOARD.Squares * BOARD.SquareSize / 2
local AWAY = CFrame.new(0, -5000, 0)
local TOO_HIGH = 14

local function crowned(): ClientTypes.Body?
	local best, streak = nil, Config.Game.Streaks.CrownAt - 1
	for _, row in ClientState.State.Players do
		if row.Streak > streak then
			best, streak = row.UserId, row.Streak
		end
	end
	local player = if best then Players:GetPlayerByUserId(best) else nil
	if player then
		for _, body in Bodies.all() do
			if body.Player == player then
				return body
			end
		end
	end
	return nil
end

return {
	At = Vector3.zero,
	Range = 260,
	Make = function(folder: Instance): (number, number) -> ()
		local bench = Bench.new(folder, CFrame.identity, 1):model("CrownSquare")
		for i = 0, 3 do
			bench
				:at(0, 0, 0, i * 90)
				:stand(BOARD.SquareSize, 0.08, 0.7, 0, 0.02, BOARD.SquareSize / 2 - 0.4, "Brass+", {
					Drawn = true,
					Shadow = false,
					Material = Enum.Material.Neon,
				})
		end
		bench:stand(BOARD.SquareSize - 1.6, 0.05, BOARD.SquareSize - 1.6, 0, 0.02, 0, "Brass", {
			Drawn = true,
			Shadow = false,
			Transparency = 0.45,
			Material = Enum.Material.Neon,
		})
		local model = bench.Folder :: Model
		model.WorldPivot = CFrame.identity
		model:PivotTo(AWAY)
		local last = AWAY
		return function()
			local body = crowned()
			local at = AWAY
			if body then
				local p = body.Root.Position
				if math.abs(p.X) < HALF and math.abs(p.Z) < HALF and p.Y < TOO_HIGH then
					local size = BOARD.SquareSize
					at = CFrame.new((math.floor(p.X / size) + 0.5) * size, 0, (math.floor(p.Z / size) + 0.5) * size)
				end
			end
			if at ~= last then
				last = at
				model:PivotTo(at)
			end
		end
	end,
}
