--!strict
--[[
	Locks: the hair that hangs. Little Sister's two braids and Big Sister's waves, each a row of pieces that follow how fast they
	run: every piece hears of it a little later than the one above. The same speed gives the same picture.
	`wear` keeps them moving on a body, `lay` puts them somewhere for copies in scenes.
]]

local ClientTypes = require("../../ClientTypes")
local Quality = require("../../Fx/Quality")
local RunService = game:GetService("RunService")

type Strand = {
	Name: string, -- its pieces are called Name1, Name2, ...
	At: Vector3, -- where it begins, seen from the head
	Lean: Vector3, -- which way it hangs when nothing blows; down is -y
	Weight: number, -- studs per second of wind that lift it half-way
	Pieces: { Vector3 }, -- round ones, each a little into the next
}

-- Three knots, the band, and a tuft.
local BRAID = {
	Vector3.new(0.44, 0.52, 0.42),
	Vector3.new(0.42, 0.5, 0.4),
	Vector3.new(0.38, 0.46, 0.36),
	Vector3.new(0.27, 0.2, 0.27),
	Vector3.new(0.3, 0.52, 0.28),
}

local STRANDS: { [string]: { Strand } } = {
	Younger = {
		{
			Name = "BraidL",
			At = Vector3.new(-0.6, -0.34, -0.36),
			Lean = Vector3.new(-0.12, -1, -0.62),
			Weight = 26,
			Pieces = BRAID,
		},
		{
			Name = "BraidR",
			At = Vector3.new(0.6, -0.34, -0.36),
			Lean = Vector3.new(0.12, -1, -0.62),
			Weight = 26,
			Pieces = BRAID,
		},
	},
	Elder = {
		{
			Name = "WaveFront",
			At = Vector3.new(0.56, -0.1, -0.3),
			Lean = Vector3.new(0.16, -1, -0.56),
			Weight = 34,
			Pieces = {
				Vector3.new(0.52, 0.74, 0.5),
				Vector3.new(0.62, 0.78, 0.54),
				Vector3.new(0.54, 0.76, 0.46),
				Vector3.new(0.36, 0.7, 0.32),
			},
		},
		{
			Name = "WaveBack",
			At = Vector3.new(0.12, -0.12, 0.62),
			Lean = Vector3.new(0.14, -1, 0.3),
			Weight = 38,
			Pieces = {
				Vector3.new(1.3, 0.86, 0.56),
				Vector3.new(1.24, 0.9, 0.52),
				Vector3.new(0.98, 0.84, 0.44),
				Vector3.new(0.62, 0.76, 0.32),
			},
		},
	},
}
local TIE = 4 -- which piece of a braid is the band
local BLINKS = 200 -- studs per second: faster than this she has been put somewhere else
local INTO = 0.76 -- of a piece, before the next one begins
local HEARS, LAG = 15, 0.05 -- how fast the first piece follows, and the seconds each next one is later
local MOST = 5 -- pieces in the longest strand
local BREEZE = Vector3.new(1.2, 0, 0.8)

local Locks = {}

local function build(add: any, whose: string, color: (i: number) -> Color3)
	for _, strand in STRANDS[whose] do
		for i, size in strand.Pieces do
			local piece =
				add("Head", size, CFrame.new(strand.At), color(i), { Name = strand.Name .. i, Shape = "Ball" })
			piece.CastShadow = false
		end
	end
end

function Locks.braids(add: any, hair: Color3, band: Color3)
	build(add, "Younger", function(i)
		return if i == TIE then band else hair
	end)
end

function Locks.waves(add: any, hair: Color3, shine: Color3)
	build(add, "Elder", function(i)
		return if i % 2 == 0 then shine else hair
	end)
end

local function piecesOf(model: Instance, strand: Strand): { BasePart }
	local list = {}
	for i = 1, #strand.Pieces do
		list[i] = model:FindFirstChild(strand.Name .. i) :: BasePart
	end
	return list
end

-- wind(i): what blows on piece i, in the world.
local function hang(head: BasePart, strand: Strand, pieces: { BasePart }, wind: (i: number) -> Vector3, t: number)
	local from = strand.At
	local rest = strand.Lean.Unit
	for i, piece in pieces do
		local blows = head.CFrame:VectorToObjectSpace(wind(i) + BREEZE * math.sin(t * 1.4 + i * 0.7))
		-- They swing round the shoulders: never into the body, only out and back.
		local way = rest * strand.Weight + blows * (0.5 + 0.18 * i)
		way += Vector3.new(math.sin(i * 1.9 + strand.At.X) * 2.4, 0, 0) -- waves, not planks
		way = way.Unit
		if math.abs(strand.At.X) > 0.4 and way.X * strand.At.X < 0 then
			way = Vector3.new(0, way.Y, way.Z).Unit
		end
		local long = piece.Size.Y
		local across = Vector3.xAxis - way * way.X
		across = if across.Magnitude > 0.05 then across.Unit else Vector3.zAxis
		local weld = piece:FindFirstChildOfClass("Weld")
		if weld then
			weld.C0 = CFrame.fromMatrix(from + way * long / 2, across, -way, across:Cross(-way))
		end
		from += way * long * INTO
	end
end

local function styleOf(model: Instance): string
	return if model:GetAttribute("Style") == "Elder" then "Elder" else "Younger"
end

-- For copies in scenes: with this wind, at this time.
function Locks.lay(model: Model, wind: Vector3, t: number)
	local head = model:FindFirstChild("Head") :: BasePart?
	if not head then
		return
	end
	for _, strands in STRANDS do
		for _, strand in strands do
			hang(head, strand, piecesOf(model, strand), function()
				return wind
			end, t)
		end
	end
end

function Locks.wear(model: Model, maid: ClientTypes.Maid)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart?
	local head = model:FindFirstChild("Head") :: BasePart?
	if not (root and head) then
		return
	end
	local pieces: { [Strand]: { BasePart } } = {}
	for _, strands in STRANDS do
		for _, strand in strands do
			pieces[strand] = piecesOf(model, strand)
		end
	end
	local winds: { Vector3 } = table.create(MOST, Vector3.zero)
	local now, due, last = 0, 0, root.Position
	maid:Connect(RunService.Heartbeat, function(dt: number)
		if dt <= 0 then
			return
		end
		now += dt
		-- Her place, not her speed: the one who waits is moved by hand and has none.
		local speed = (root.Position - last) / dt
		last = root.Position
		winds[1] = winds[1]:Lerp(if speed.Magnitude < BLINKS then -speed else Vector3.zero, 1 - math.exp(-HEARS * dt))
		for i = 2, MOST do
			winds[i] = winds[i]:Lerp(winds[i - 1], 1 - math.exp(-dt / LAG))
		end
		if now < due then
			return
		end
		-- Far away a few pictures a second are enough.
		local detail = Quality.at(root.Position)
		due = now + (if detail > 0.6 then 0 elseif detail > 0 then 1 / 20 else 1 / 5)
		for _, strand in STRANDS[styleOf(model)] do
			hang(head, strand, pieces[strand], function(i)
				return winds[i]
			end, now)
		end
	end)
end

return Locks
