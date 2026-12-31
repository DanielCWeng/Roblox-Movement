--!strict
--[[
	Five Moves Deep and To the Very End. While he counts he sits at a table of light, and over it stand as many squares as he has
	moves to find; each one he has found fills. Then the squares go along as his blows.
]]

local Animator = require("../../../Anim/Animator")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Seat = require("../Seat")

type Cue = ClientTypes.Cue

local MOVES: any = Characters.get("Gukesh").Moves
local NEON = Enum.Material.Neon
local SITS = 9 -- frame at which there is something to sit on
local FULL = 180 -- frames: longer than he can count
local CELL, HIGH = 0.72, 7.3 -- of the row of squares, and how high it stands over the floor
local GAP = 1.2

type Tile = { Edge: BasePart, Fill: BasePart, Since: number? }
type Row = { Tiles: { Tile }, Frame: number }
local rows: { [ClientTypes.Body]: Row } = {} -- his own cast has another number on his screen than on the server, his body hasn't

local function count(cue: Cue)
	local body = cue.Body
	local most = ((if cue.Move then cue.Move.Params else MOVES.FiveDeep.Params) :: any).Most
	cue:Wait(SITS)
	Look.sound("SitsDown", body.Root)
	local chair, board = Look.put(Seat.chair(true), cue.Maid), Look.put(Seat.table(true), cue.Maid)
	local tiles: { Tile } = {}
	for i = 1, most do
		tiles[i] = {
			Edge = Pool.take("Block", Vector3.new(CELL, CELL, 0.1), Pool.Away, { Color = Look.Ink }),
			Fill = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Gold, Material = NEON }),
		}
	end
	local row: Row = { Tiles = tiles, Frame = 0 }
	rows[cue.Body] = row
	cue.Maid:Add(Hands.draw(body, FULL, function(frame)
		row.Frame = frame
		local floor = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector))
		local rises = 1 - (1 - math.min(1, frame / 6)) ^ 3
		chair:PivotTo(floor * CFrame.new(0, -1.6 * (1 - rises), 0))
		board:PivotTo(floor * CFrame.new(0, -2.6 * (1 - rises), 0))
		for i, tile in tiles do
			local at = floor * CFrame.new((i - (most + 1) / 2) * CELL * GAP, HIGH, 0)
			tile.Edge.CFrame = at
			if tile.Since then
				-- Set down a little too hard, then it lies still.
				local age = math.min(1, (frame - tile.Since) / 8)
				local side = CELL * (0.72 + 0.6 * (1 - age))
				tile.Fill.Size = Vector3.new(side, side, 0.16)
				tile.Fill.CFrame = at * CFrame.Angles(0, 0, math.pi / 4 * (1 - age))
			end
		end
	end, function()
		rows[cue.Body] = nil
		for _, tile in tiles do
			Pool.give(tile.Edge)
			Pool.give(tile.Fill)
		end
	end))
	cue:Wait(FULL)
end

local function deeper(cue: Cue)
	local n, most = cue.Data.Count :: number, cue.Data.Of :: number
	local row = rows[cue.Body]
	if row and row.Tiles[n] then
		row.Tiles[n].Since = row.Frame
	end
	local body = cue.Body
	Look.sound(if n == most then "CountsFull" else "Counts", body.Root, { Pitch = 0.9 + n * 0.09 })
	-- And a line to whoever it is about, a little longer each time.
	local from = Look.onFloor(Hands.feet(body))
	local way = Look.flat(body.Root.CFrame.LookVector)
	Look.line(from + way * 3, from + way * (3 + n * 4), 0.5, 0.3, if n == most then Look.Paper else Look.Gold)
	if n == most then
		Look.box(from, 6, 6, 0.4)
	end
end

-- On the way there are three of him, each a move behind.
local function goes(cue: Cue)
	Fx.afterimage(cue.Body, Look.Ghost, 0.3)
	Look.sound("Rush", cue.Body.Root)
	for _ = 1, if Look.isSimple(cue.Body.Root.Position) then 1 else 3 do
		cue:Wait(2)
		Fx.afterimage(cue.Body, Look.Ghost, 0.24)
	end
	if cue.Mine then
		Fx.speedLines(0.5, 0.3)
	end
end

local SIDES = { "Left", "Right", "Left", "Right", "Left", "Right" }
local function blows(cue: Cue)
	local every = cue.Data.Every :: number
	cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 9) - 1))
	for i = 1, cue.Data.Count - 1 do
		local root = cue.Body.Root.CFrame
		local hand = Hands.at(cue.Body, SIDES[(i - 1) % #SIDES + 1])
		Look.stamp(CFrame.lookAlong(hand, root.LookVector), 2 + i * 0.16, 0.18, if i % 2 == 0 then Look.Ghost else nil)
		cue:Wait(every)
	end
end

local function last(cue: Cue)
	local body, n = cue.Body, cue.Data.Count :: number
	Animator.play(body, "DeepLast", "Action", { FadeSeconds = 0.04 })
	local root = body.Root.CFrame
	local hand = CFrame.lookAlong(Hands.at(body, "Right"), root.LookVector)
	Look.sound("LastBlow", body.Root, { Pitch = 1.25 - n * 0.06 })
	-- As many squares behind each other as he had counted; in a crowd every other one, and always the last.
	local step = if Look.isSimple(root.Position) then 2 else 1
	for i = 1 + (n - 1) % step, n, step do
		Look.stamp(
			hand * CFrame.new(0, 0, -0.9 * i),
			2 + 0.7 * i,
			0.2 + 0.03 * i,
			if i % 2 == 0 then Look.Ghost else nil
		)
	end
	Fx.streaks(root, 3 + n, 6 + n, Look.Paper)
	Fx.dust(Hands.feet(body), 2 + n)
	if n >= 5 then
		Fx.ring(root * CFrame.new(0, 0, -3), 6 + n * 1.6, 0.24, Look.Paper)
	end
end

return {
	FiveDeep = count,
	ToTheEnd = count,
	Deeper = deeper,
	FiveBlows = goes,
	SevenBlows = goes,
	DeepBlows = blows,
	DeepLast = last,
}
