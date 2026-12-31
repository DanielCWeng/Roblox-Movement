--!strict
-- The Meadow: what its rules look like, what it is from outside, and how it ends. docs/v3/scenes/anna.md

local Bodies = require("../../Bodies")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Fx = require("../../Fx/Fx")
local Look = require("./Look")
local Meadow = require("@self/Meadow")
local Sets = require("@self/Sets")
local Shell = require("@self/Shell")
local Timeline = require("../../Fx/Timeline")

type Maid = ClientTypes.Maid

local BREAKS = 0.6 -- seconds
local TURF_EVERY = 0.12

local function build(folder: Folder, center: CFrame, maid: Maid)
	Meadow.run(Meadow.build(folder, center, maid), maid)
	Look.sound("Birds", (center * CFrame.new(0, 14, -30)).Position)
end

local Cues: { [string]: (CFrame, Folder, { [string]: any }) -> () } = {
	-- The squares of a lane jump and turn yellow, from the edge she will come from. An arrow says the same to who looks ahead.
	Lane = function(_, folder, data)
		local meadow = Meadow.of(folder)
		if not meadow then
			return
		end
		Meadow.warn(meadow, data.Lane, data.File, data.Back, data.Seconds)
		local line = Meadow.line(meadow, data.Lane, data.File, data.Back)
		Look.sound("LaneTrembles", line.Position)
		local from = line * CFrame.new(0, 0.5, -4)
		Fx.arrow(from.Position, (from * CFrame.new(0, 0, -70)).Position, 3, data.Seconds, Look.Brass)
	end,
	-- She was in the way of one, and none of them would ever run her over: up, and on, quicker than before.
	Lift = function(_, folder, data)
		local body = Bodies.get(data.Fighter)
		if not (Meadow.of(folder) and body) then
			return
		end
		local floor = Look.floor(body.Root.Position)
		Look.sound("Lift", body.Root)
		Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), 12, 0.3, Look.Brass)
		Fx.dust(floor, 6)
		Fx.star(body.Root.Position + Vector3.new(0, 3, 0), 4, Look.Moon)
		if body.IsLocal then
			Fx.speedLines(0.5, 0.5)
		end
		local turfAt = 0
		Timeline.add(data.Seconds, function(t)
			if t * data.Seconds < turfAt or not body.Root.Parent then
				return
			end
			turfAt += TURF_EVERY
			local pace = body.Root.AssemblyLinearVelocity
			if pace.Magnitude > 6 then
				Look.turf(Look.floor(body.Root.Position), -Look.flat(pace), 3)
			end
		end)
	end,
}

-- Where hers ends stands a fence. It moves when the other place gains on it.
local function half(folder: Folder, origin: CFrame, side: number, maid: Maid): (number) -> ()
	local meadow = Meadow.build(folder, origin, maid, side)
	Meadow.run(meadow, maid)
	local rails: { { Part: BasePart, At: CFrame } } = {}
	local function rail(size: Vector3, where: CFrame, color: Color3)
		local part = Build.part("Block", size, origin * where, color, { Anchored = true, Shadow = false })
		part.Parent = folder
		table.insert(rails, { Part = part, At = where })
	end
	for i = -9, 9 do
		rail(Vector3.new(0.7, 5, 0.7), CFrame.new(i * 6, 2.3, 0) * Build.turn(0, 0, i % 3 * 3 - 3), Look.Milk)
		rail(Vector3.new(6.4, 0.6, 0.3), CFrame.new(i * 6 + 3, 1.7, 0) * Build.turn(0, 0, 4), Look.Brass)
		rail(Vector3.new(6.4, 0.6, 0.3), CFrame.new(i * 6 + 3, 3.4, 0) * Build.turn(0, 0, 4), Look.Milk)
	end
	return function(seam)
		for _, tile in meadow.Tiles do
			tile.Part.Transparency = if (tile.At.Position.Z - seam) * side > -5 then 0 else 1
		end
		for _, one in rails do
			one.Part.CFrame = origin * CFrame.new(0, 0, seam + side * 0.3) * one.At
		end
	end
end

-- Rolled up like a carpet, from the lake towards the door.
local function falls(folder: Folder)
	local meadow = Meadow.of(folder)
	if not meadow then
		return
	end
	meadow.Gone = true
	Look.sound("MeadowBreaks", (meadow.Center * CFrame.new(0, 8, 0)).Position)
	for _, one in meadow.Cows do
		one.Cow.Show(false)
	end
	Timeline.add(BREAKS, function(t)
		for _, one in meadow.Parts do
			local late = math.clamp((one.At.Position.Z + 210) / 420, 0, 1) * 0.5
			local u = math.clamp((t - late) / 0.5, 0, 1)
			if u > 0 then
				one.Part.CFrame = meadow.Center
					* CFrame.new(0, 60 * u * u, 40 * u * u)
					* one.At
					* CFrame.Angles(u * 2.4, 0, 0)
			end
		end
	end)
end

return {
	Build = build,
	Lighting = {
		Ambient = Color3.fromRGB(168, 150, 140),
		OutdoorAmbient = Color3.fromRGB(168, 150, 140),
		Brightness = 2.5,
		ClockTime = 16.4,
		EnvironmentDiffuseScale = 0.2,
		EnvironmentSpecularScale = 0.1,
		Atmosphere = false,
		Bloom = { Intensity = 0.4, Size = 22, Threshold = 1.5 },
		ColorCorrection = { Contrast = 0.08, Saturation = 0.08, TintColor = Color3.fromRGB(255, 244, 226) },
	},
	Cues = Cues,
	Shell = Shell,
	Break = falls,
	Side = half,
	Sets = Sets,
}
