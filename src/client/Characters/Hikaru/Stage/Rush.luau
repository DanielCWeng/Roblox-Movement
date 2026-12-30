--!strict
-- Rush: the fall through every line at once. Lines of play come towards us and split, and what they split into splits again.

local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Props = require("./Props")
local Quality = require("../../../Fx/Quality")

local DEEP = 170 -- studs from the end of the tunnel to behind the camera
local BEHIND = 16
local LINES, SQUARES = 68, 60
local FORK = 13 -- studs in which the two halves of a split line drift apart

type Path = { Turn: number, Out: number, Offset: number, Long: number, Wide: number, Twist: number }

local Rush = {}

-- at: the middle of the tunnel at the camera's height, looking down it.
function Rush.fall(stage: ClientTypes.Stage, at: CFrame)
	local share = math.max(0.4, Quality.limits().Detail)
	local random = Random.new(2718)
	local function path(near: number, far: number): Path
		return {
			Turn = random:NextNumber(0, math.pi * 2),
			Out = random:NextNumber(near, far),
			Offset = random:NextNumber(0, 1),
			Long = random:NextNumber(16, 46),
			Wide = random:NextNumber(0.14, 0.55),
			Twist = random:NextNumber(0.2, 0.5) * (if random:NextInteger(0, 1) == 0 then -1 else 1),
		}
	end
	local lines = {}
	for i = 1, math.ceil(LINES * share) do
		local color = if i % 9 == 0 then Look.Amber elseif i % 3 == 0 then Look.Paper else Look.Mint
		local arrows = {}
		for half = 1, 2 do
			local arrow = Look.arrow(color)
			stage.Maid:Add(arrow.Give)
			arrows[half] = arrow
		end
		lines[i] = {
			Path = path(4, 17),
			Stem = Props.bar(color, stage.Folder, stage.Maid),
			Arrows = arrows,
		}
	end
	local squares = {}
	for i = 1, math.ceil(SQUARES * share) do
		squares[i] = {
			Path = path(3.4, 20),
			Part = Props.bar(
				if i % 2 == 0 then Look.Paper else Look.Mint:Lerp(Look.Night, 0.45),
				stage.Folder,
				stage.Maid
			),
		}
	end
	local function spot(turn: number, out: number, z: number): Vector3
		return at * Vector3.new(math.cos(turn) * out, math.sin(turn) * out, z)
	end
	stage:Each(function(t)
		local u = t / stage.Seconds
		local gone = 0.5 * u + 1.7 * u ^ 2.4 -- faster and faster
		local open = Props.smooth(0.3 + u * 5)
		for _, line in lines do
			local p: Path = line.Path
			local z = ((gone + p.Offset) % 1) * DEEP - DEEP + BEHIND
			local turn = p.Turn + u * p.Twist
			local wide = p.Wide * open * math.clamp((z + DEEP - BEHIND) / 30, 0, 1)
			-- The stem comes last: its point is ahead, on the way into the deep.
			local fork = spot(turn, p.Out, z - p.Long)
			line.Stem.Size = Vector3.new(wide, wide, p.Long)
			line.Stem.CFrame = CFrame.lookAt((spot(turn, p.Out, z) + fork) / 2, fork)
			for half, arrow in line.Arrows do
				local side = (half - 1.5) * 2
				arrow.Place(fork, spot(turn + side * 0.5, p.Out + side * 2.2, z - p.Long - FORK), wide * 0.8)
			end
		end
		for i, square in squares do
			local p: Path = square.Path
			local z = ((gone * 1.15 + p.Offset) % 1) * DEEP - DEEP + BEHIND
			local size = (0.6 + p.Wide * 3) * open
			square.Part.Size = Vector3.new(size, size, 0.08)
			square.Part.CFrame = CFrame.new(spot(p.Turn - u * p.Twist, p.Out, z))
				* at.Rotation
				* CFrame.Angles(t * 3 + i, t * 2 * p.Twist * 4, i)
		end
	end)
end

return Rush
