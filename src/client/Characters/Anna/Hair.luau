--!strict
--[[
	Hair: long, straight and blond, parted in the middle: a curtain on each side of her face and one down her back. Each piece hears
	of the wind a little later than the one above it, so the same speed always gives the same picture.
	`wear` keeps it moving on a body; `lay` puts it somewhere for scenes, whose copies of a body have nobody to move it.
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local RunService = game:GetService("RunService")

type Strand = {
	Name: string, -- pieces are called Name1, Name2, ...
	At: Vector3, -- where it begins, seen from the head
	Lean: Vector3, -- which way it hangs when nothing blows
	Weight: number, -- studs per second of wind that lift it half-way
	Pieces: { Vector3 },
}

local STRANDS: { Strand } = {
	{
		Name = "HairL",
		At = Vector3.new(-0.64, 0.1, -0.3),
		Lean = Vector3.new(0.02, -1, -0.24),
		Weight = 40,
		Pieces = { Vector3.new(0.26, 0.66, 0.52), Vector3.new(0.3, 0.64, 0.36), Vector3.new(0.24, 0.56, 0.26) },
	},
	{
		Name = "HairR",
		At = Vector3.new(0.64, 0.1, -0.3),
		Lean = Vector3.new(-0.02, -1, -0.24),
		Weight = 40,
		Pieces = { Vector3.new(0.26, 0.66, 0.52), Vector3.new(0.3, 0.64, 0.36), Vector3.new(0.24, 0.56, 0.26) },
	},
	{
		Name = "HairB",
		At = Vector3.new(0, 0.1, 0.66),
		Lean = Vector3.new(0, -1, 0.26),
		Weight = 30,
		Pieces = {
			Vector3.new(1.3, 0.62, 0.34),
			Vector3.new(1.26, 0.62, 0.32),
			Vector3.new(1.12, 0.6, 0.28),
			Vector3.new(0.84, 0.5, 0.22),
		},
	},
}
local BLINKS = 200 -- faster than this she has been put somewhere else
local SHARPNESS = { 14, 10, 7.5, 6 } -- per second: how soon a piece hears of the wind
local OVERLAP = 0.1
local CLEAR = 0.16 -- hair leaves the body by so much for every stud it falls
local FAR = 110 -- studs from the camera: nobody sees it move

local Hair = {}

type Put = (part: BasePart, offset: CFrame) -> ()

local function hang(model: Model, strand: Strand, wind: (index: number) -> Vector3, t: number, put: Put?)
	local head = model:FindFirstChild("Head") :: BasePart?
	local torso = model:FindFirstChild("UpperTorso") :: BasePart?
	if not (head and torso) then
		return
	end
	local place: Put = put or Build.move
	local from = strand.At
	for i, size in strand.Pieces do
		local part = model:FindFirstChild(strand.Name .. i) :: BasePart?
		if not part then
			return
		end
		local blows = head.CFrame:VectorToObjectSpace(wind(i))
		local wave = math.sin(t * (2 + blows.Magnitude * 0.3) - i * 0.9 + strand.At.X * 3)
		local down = head.CFrame:VectorToObjectSpace(Vector3.new(0, -strand.Weight, 0))
		local way = down + strand.Lean * Vector3.new(1, 0, 1) * strand.Weight + blows
		way += Vector3.new(wave, 0, wave * 0.5) * (0.8 + blows.Magnitude * 0.12)
		-- Never through her back or her chest, whichever way she leans.
		local chest = torso.CFrame:ToObjectSpace(head.CFrame)
		local seen = chest:VectorToWorldSpace(way)
		local least = math.abs(seen.Y) * CLEAR
		seen = Vector3.new(
			seen.X,
			math.min(seen.Y, -4),
			if strand.At.Z > 0 then math.max(seen.Z, least) else math.min(seen.Z, -least)
		)
		way = chest:VectorToObjectSpace(seen).Unit
		local to = from + way * (size.Y - OVERLAP)
		local across = Vector3.xAxis - way * way.X
		across = if across.Magnitude > 0.05 then across.Unit else Vector3.zAxis
		place(part, CFrame.fromMatrix((from + to) / 2, across, -way))
		from = to
	end
end

-- long: pieces of each strand; all of them unless somebody wears it short.
function Hair.grow(model: Model, color: Color3, long: number?)
	local head = model:FindFirstChild("Head") :: BasePart
	for _, strand in STRANDS do
		for i, size in strand.Pieces do
			if i > (long or 99) then
				break
			end
			local part =
				Build.part("Block", size, head.CFrame, if i % 2 == 0 then Build.lighter(color, 0.12) else color, {
					Name = strand.Name .. i,
					Shadow = i == 1,
				})
			part.Parent = model
		end
		-- In its place before it is held there: a weld doesn't move anything that isn't in the world yet.
		hang(
			model,
			strand,
			function()
				return Vector3.zero
			end,
			0,
			function(part, offset)
				part.CFrame = head.CFrame * offset
				Build.weld(head, part)
			end
		)
	end
end

-- wind: what blows on her, in the world. The same for all pieces.
function Hair.lay(model: Model, wind: Vector3, t: number)
	for _, strand in STRANDS do
		hang(model, strand, function()
			return wind
		end, t)
	end
end

function Hair.wear(model: Model, maid: ClientTypes.Maid)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	local winds = { Vector3.zero, Vector3.zero, Vector3.zero, Vector3.zero }
	maid:Connect(RunService.RenderStepped, function(dt: number)
		local eye = workspace.CurrentCamera.CFrame.Position
		if (root.Position - eye).Magnitude > FAR then
			return
		end
		local pace = root.AssemblyLinearVelocity
		pace = if pace.Magnitude > BLINKS then Vector3.zero else pace
		for i, sharp in SHARPNESS do
			winds[i] = winds[i]:Lerp(-pace, 1 - math.exp(-sharp * dt))
		end
		for _, strand in STRANDS do
			hang(model, strand, function(i)
				return winds[i]
			end, os.clock())
		end
	end)
end

return Hair
