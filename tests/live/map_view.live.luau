--[[
	How much of the map a phone has to draw: from the corners and the edges, where one looks over the whole table, what is
	in the picture stays within Config.Place.Budget.InView. docs/v3/MAP.md, section 8.
]]

local roblox = require("@lune/roblox")

local Arena = require("./Arena")
local Cast = require("../../tools/viewer/lib/Cast")
local Place = require("../../src/shared/Config/Place")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local EDGE = Place.Table.HalfSize - 12
-- x, z, and the height of the floor if it isn't the table.
local SPOTS = {
	{ EDGE, EDGE },
	{ -EDGE, -EDGE },
	{ EDGE, -EDGE },
	{ -EDGE, EDGE },
	Place.Spawns[8],
	Place.Spawns[10],
	{ 0, 0 },
	{ -108, -60 },
	-- In the hall under the table: both ends, the middle, a bridge, and on the stairs, where one sees something of both sides.
	{ -230, 40, Place.Subway.Floor },
	{ 230, -30, Place.Subway.Floor },
	{ 0, 60, Place.Subway.Floor },
	{ 60, 0, Place.Subway.Floor + Place.Subway.Bridges.Height },
	{ -130, -60, -11 },
	{ -126.5, 182, -7.5 },
}
local LOOKS = 16 -- directions
local DOWN = 0.12
local TAN_UP = math.tan(math.rad(35))
local TAN_SIDE = TAN_UP * 16 / 9
local COS_UP, COS_SIDE = math.sqrt(1 + TAN_UP ^ 2), math.sqrt(1 + TAN_SIDE ^ 2)

local function inPicture(from: any, part: any): boolean
	local own = from:PointToObjectSpace(part.Position)
	local round, far = part.Size.Magnitude / 2, -own.Z
	return far > -round
		and math.abs(own.X) - far * TAN_SIDE <= round * COS_SIDE
		and math.abs(own.Y) - far * TAN_UP <= round * COS_UP
end

return function(T: any)
	local arena = Arena.new({ map = true, players = { "Ann" }, clientFps = 30 })
	arena:frames(40)
	local ann = arena.stage:player("Ann")
	local cast = Cast.find(arena.stage)
	local space = ann.client:service("Workspace")

	local function most(spot: { number }): (number, number, number)
		local y = (spot[3] or 0) + 0.5
		local at = Vector3.new(spot[1], y, spot[2])
		cast:become(ann, "Gotham", CFrame.lookAt(at, Vector3.new(0, y, -1)))
		arena:frames(150) -- until everything far away has gone
		local eye = space.CurrentCamera.CFrame.Position
		local drawn, worst, across = {}, 0, 0
		local below = eye.Y < -1
		for _, part in space:GetDescendants() do
			if part:IsA("BasePart") and part.Transparency < 1 and part.LocalTransparencyModifier < 1 then
				table.insert(drawn, part)
				local other = part:FindFirstAncestor("Place") and (part.Position.Y < -5) ~= below
				across += if other then 1 else 0
			end
		end
		for i = 1, LOOKS do
			local turn = i / LOOKS * 2 * math.pi
			local from = CFrame.lookAt(eye, eye + Vector3.new(math.sin(turn), -DOWN, math.cos(turn)))
			local count = 0
			for _, part in drawn do
				count += if inPicture(from, part) then 1 else 0
			end
			worst = math.max(worst, count)
		end
		return worst, #drawn, across
	end

	T.it("on a phone there are never too many parts in the picture", function()
		arena.stage:module(ann, "Modes.Settings").set("Effects", "Low")
		for _, spot in SPOTS do
			local worst, drawn, across = most(spot)
			print(
				`  {spot[1]}, {spot[2]}: {drawn} parts drawn, {across} of them on the other side of the table, at most {worst} in the picture`
			)
			T.truthy(worst <= Place.Budget.InView, `{worst} parts from {spot[1]}, {spot[2]}`)
		end
	end)
end
