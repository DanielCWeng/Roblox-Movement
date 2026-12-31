--!strict
-- The Hall of Kings: what its rules look like, and the black ball of thread it is from outside. docs/v3/scenes/polgar.md

local Bodies = require("../../Bodies")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Cord = require("./Cord")
local Crown = require("./Crown")
local Dome = require("../../Model/Dome")
local Fx = require("../../Fx/Fx")
local Hall = require("@self/Hall")
local Look = require("./Look")
local RunService = game:GetService("RunService")
local Sets = require("@self/Sets")
local Timeline = require("../../Fx/Timeline")

type Maid = ClientTypes.Maid

local NIGHT, EDGE = Color3.fromRGB(26, 13, 19), Color3.fromRGB(58, 26, 34)
local THREADS = 7 -- rings of thread round the ball
local BITS = 18 -- pieces of one ring
local TURNS = 0.16 -- radians per second
local THREAD_SECONDS = 0.45

local function build(folder: Folder, center: CFrame, maid: Maid)
	Hall.build(folder, center, maid)
end

local function middleOf(hall: Hall.Hall): Vector3
	return hall.Center.Position
end

local Cues: { [string]: (CFrame, Folder, { [string]: any }) -> () } = {
	-- He falls past the edge, so that nobody needs to look up: what counts is on the floor. A thread shows whose blow it was.
	KingFalls = function(_, folder, data)
		local hall = Hall.of(folder)
		local king = hall and hall.Kings[data.Index]
		if not (hall and king) then
			return
		end
		local out = Look.flat(king.Foot.Position - middleOf(hall))
		local victim = data.On and Bodies.get(data.On)
		if victim then
			local cord = Cord.new(0.3)
			Timeline.add(THREAD_SECONDS, function(t)
				cord.Place(victim.Root.Position, king.Crown, 0.2 + t * 3, t * 16)
			end, cord.Give)
		end
		if data.Index < #hall.Kings then
			Hall.topple(hall, data.Index, out)
		end
	end,
	KingRises = function(_, folder, data)
		local hall = Hall.of(folder)
		if hall then
			Hall.raise(hall, data.Index)
			local king = hall.Kings[data.Index]
			if king then
				Look.sound("KingRises", king.Foot.Position)
				Fx.dust(king.Foot.Position, 9)
			end
		end
	end,
	-- The last one comes into the middle, on everybody: his shadow is there first.
	LastKing = function(_, folder, data)
		local hall = Hall.of(folder)
		local king = hall and hall.Kings[#hall.Kings]
		if not (hall and king) then
			return
		end
		local middle = middleOf(hall)
		local mine = Bodies.mine()
		local isTheirs = mine ~= nil and mine.Character.Id ~= "Polgar"
		Hall.topple(hall, #hall.Kings, Look.flat(middle - king.Foot.Position), data.Seconds)
		Fx.square(Fx.down(middle + Vector3.new(0, 0.12, 0)), 30, data.Seconds, Look.Red, { Danger = isTheirs })
	end,
	Floor = function(_, folder, data)
		local hall = Hall.of(folder)
		if hall and hall.Radius ~= data.Radius then
			Hall.floor(hall, data.Radius)
			Look.sound("FloorBreaks", middleOf(hall))
		end
	end,
}

-- A ball of night, wound round with red thread that goes on winding, and a paper crown on top.
local function shell(folder: Folder, at: CFrame, radius: number, maid: Maid): (number) -> ()
	local dome = Dome.new({
		Radius = radius,
		Rows = 6,
		Around = 24,
		Colors = { NIGHT, EDGE },
		Gap = 0.006,
		Material = Enum.Material.SmoothPlastic,
		Thick = 0.6,
	}, folder)
	dome.Draw(at, 1)
	Look.sound("HallOpens", at.Position)
	Fx.ring(Fx.down(at.Position + Vector3.new(0, 1, 0)), radius * 3, 0.3, Look.Red)
	Fx.dust(at.Position, radius)
	local out = radius + 0.5
	local long = 2 * math.pi * out / BITS * 1.02
	local rings: { { BasePart } } = {}
	for i = 1, THREADS do
		rings[i] = {}
		for bit = 1, BITS do
			local part =
				Build.part("Block", Vector3.new(long, 0.34, 0.34), at, if i % 3 == 0 then Look.Brass else Look.Red, {
					Material = Enum.Material.Neon,
					Anchored = true,
					Shadow = false,
				})
			part.Parent = folder
			rings[i][bit] = part
		end
	end
	local crown = Crown.model(radius * 0.7)
	for _, part in crown:GetChildren() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end
	crown:PivotTo(at * CFrame.new(0, radius + 2.4, 0))
	crown.Parent = folder
	local began = os.clock()
	local link = RunService.RenderStepped:Connect(function()
		local t = os.clock() - began
		local wound = math.clamp(t / 0.6, 0, 1)
		for i, ring in rings do
			local tilt = at * CFrame.Angles(0, i * 2.4 + t * TURNS, 0) * CFrame.Angles(math.rad(24 + i * 19), 0, 0)
			for bit, part in ring do
				local place = tilt * CFrame.Angles(0, bit / BITS * math.pi * 2, 0) * CFrame.new(0, 0, -out)
				local shows = bit / BITS <= wound and place.Position.Y > at.Position.Y - 1
				part.CFrame = place
				part.Transparency = if shows then 0 else 1
			end
		end
	end)
	local function shreds(count: number, speed: number)
		local up = CFrame.lookAlong(at.Position + Vector3.new(0, radius * 0.6, 0), Vector3.yAxis)
		Fx.squares(up, count, speed, Look.Red)
	end
	maid:Add(function()
		link:Disconnect()
		shreds(26, 30)
		Fx.star(at.Position + Vector3.new(0, radius * 0.5, 0), radius * 0.8, Look.Paper)
		Fx.ring(Fx.down(at.Position + Vector3.new(0, 0.4, 0)), radius * 2.6, 0.35, Look.Brass)
		Fx.dust(at.Position, radius)
	end)
	return function(share)
		dome.Draw(at, 1, 0.25 + 0.75 * share)
		shreds(6, 18)
	end
end

local function half(folder: Folder, origin: CFrame, side: number, maid: Maid): (number) -> ()
	local hall = Hall.build(folder, origin, maid, side)
	-- The seam on her side is one thread, with a knot on every square.
	local seamParts: { { Part: BasePart, X: number } } = {}
	for i = -14, 14 do
		local part = Build.part("Block", Vector3.new(4.2, 0.3, 0.3), origin, Look.Red, {
			Material = Enum.Material.Neon,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		local knot = Build.part("Block", Vector3.one * 0.8, origin, Look.Brass, {
			Material = Enum.Material.Neon,
			Anchored = true,
			Shadow = false,
		})
		knot.Parent = folder
		table.insert(seamParts, { Part = part, X = i * 4 })
		table.insert(seamParts, { Part = knot, X = i * 4 + 2 })
	end
	return function(seam)
		Hall.cut(hall, seam)
		for _, one in seamParts do
			one.Part.CFrame = origin * CFrame.new(one.X, 0.3, seam + side * 0.3)
		end
	end
end

return {
	Build = build,
	Lighting = {
		Ambient = Color3.fromRGB(146, 122, 124),
		OutdoorAmbient = Color3.fromRGB(146, 122, 124),
		Brightness = 2.1,
		ClockTime = 14.6,
		EnvironmentDiffuseScale = 0.1,
		EnvironmentSpecularScale = 0.1,
		Atmosphere = false,
		Bloom = { Intensity = 0.4, Size = 22, Threshold = 1.5 },
		ColorCorrection = { Contrast = 0.12, Saturation = 0.04, TintColor = Color3.fromRGB(255, 244, 236) },
	},
	Cues = Cues,
	Shell = shell,
	Break = function(folder: Folder)
		local hall = Hall.of(folder)
		if hall then
			Hall.fall(hall)
			Look.sound("FloorBreaks", hall.Center.Position)
		end
	end,
	Side = half,
	Sets = Sets,
}
