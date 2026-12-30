--!strict
-- The rim of the table: a wooden edge one can walk on, and behind it a wall nobody sees. Owner: MAP. MAP.md, section 4.

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")

local TABLE = Config.Place.Table
local EXPRESS = Config.Place.Express
local GATE = 9 -- half of the hole the Express drives through
local PIECE = 34

local function edge(bench: Bench.Bench, from: number, to: number, cap: string)
	local half, high, wide = TABLE.HalfSize, TABLE.RimHeight, TABLE.RimWidth
	local count = math.max(1, math.round((to - from) / PIECE))
	local long = (to - from) / count
	for i = 1, count do
		local x = from + (i - 0.5) * long
		bench:stand(long - 0.12, high - 0.7, wide - 1, x, -0.1, half + wide / 2 + 0.5, "Walnut", { Vary = true })
		bench:stand(long - 0.12, 0.8, wide, x, high - 0.8, half + wide / 2, cap, { Vary = true, Shadow = false })
	end
	bench:stand(to - from, 0.5, 0.35, (from + to) / 2, 1.2, half + 0.85, "Brass", { Drawn = true, Shadow = false })
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	local half, wide = TABLE.HalfSize, TABLE.RimWidth
	for turn = 0, 270, 90 do
		local own = bench:at(0, 0, 0, turn)
		-- North and south have the gates of the Express; seen from outside in the north it is the other way round.
		local gate = if turn == 0 then EXPRESS.X elseif turn == 180 then -EXPRESS.X else nil
		if gate then
			edge(own, -half - wide, gate - GATE, "Maple-")
			edge(own, gate + GATE, half + wide, "Maple-")
		else
			edge(own, -half, half, "Maple-")
		end
		-- Brass corners, like on an old travelling set.
		local corner = own:at(-half - wide / 2, TABLE.RimHeight, half + wide / 2)
		corner:slab(wide - 1, wide - 1, 0, 0, 0.06, "Brass", { Shadow = false })
		corner:disc(2.4, 0.5, CFrame.new(0, 0.3, 0), "Brass+")

		local thick = 8
		own:block(
			Vector3.new(half * 2 + wide * 2 + thick * 2, TABLE.WallHeight, thick),
			CFrame.new(0, TABLE.WallHeight / 2, half + wide + thick / 2),
			"Ink",
			{ Hidden = true, Name = "Wall" }
		)
	end
end
