--!strict
-- The Mothership: his world, what its rules look like, and what it is from outside. Staging: docs/v3/scenes/witty.md

local Bodies = require("../../Bodies")
local ClientTypes = require("../../ClientTypes")
local Falls = require("@self/Falls")
local Field = require("@self/Field")
local Fx = require("../../Fx/Fx")
local Herd = require("@self/Herd")
local Mothership = require("@self/Mothership")
local Paint = require("./Paint")
local Sets = require("@self/Sets")
local Shell = require("@self/Shell")
local Ship = require("@self/Ship")
local Sounds = require("../../Sound/Sounds")
local Timeline = require("../../Fx/Timeline")

type Data = { [string]: any }

local FALLS_APART = 0.6 -- seconds
local LEAP_BEFORE = 0.9 -- seconds before the great one lands its parts jump up

local function pointOf(value: any): Vector3
	return if typeof(value) == "CFrame" then value.Position else value
end

local function sound(name: string, at: any)
	Sounds.play(name, at, { Character = "Witty" })
end

local Cues: { [string]: (CFrame, Folder, Data) -> () } = {
	Beam = function(_, folder, data)
		local place = Mothership.of(folder)
		if place then
			local from, to = pointOf(data.From), pointOf(data.To)
			Mothership.sendBeam(place, from, to, data.In, data.Seconds, data.Warn, data.Radius)
			sound("ShipBeam", from)
		end
	end,
	Lifted = function(_, _, data)
		local body = Bodies.get(data.Fighter)
		if body then
			local feet = body.Root.Position - Vector3.new(0, 3, 0)
			Fx.ring(Fx.down(feet + Vector3.new(0, 0.3, 0)), 9, 0.3, Paint.Window)
			Fx.streaks(CFrame.lookAlong(feet, Vector3.yAxis), 6, 10, Paint.Green)
			sound("BeamOn", body.Root)
		end
	end,
	Knight = function(_, _, data)
		Falls.knight(pointOf(data.At), data.Seconds, data.Radius)
	end,
	Given = function(center, folder, data)
		local place = Mothership.of(folder)
		if place then
			place.Herd.Wake(data.Count)
			sound("KnightGiven", center.Position)
		end
	end,
	BigOne = function(_, folder, data)
		Falls.mark(data.Fighter, data.Seconds, data.Follows)
		local place = Mothership.of(folder)
		if place then
			place.Herd.Wake(5)
			task.delay(math.max(0, data.Seconds - LEAP_BEFORE), place.Herd.Leap)
		end
	end,
	BigOneLands = function(_, _, data)
		Falls.great(pointOf(data.At))
	end,
}

local function halve(folder: Folder, origin: CFrame, side: number, maid: ClientTypes.Maid): (number) -> ()
	local ship = Ship.build(folder, origin, side)
	ship.Light(8)
	local field = Field.build(folder, origin, maid, side)
	Herd.build(folder, origin, maid, side)
	return function(seam)
		field.Cut(side, seam)
		ship.Cut(side, seam)
	end
end

return {
	Build = Mothership.build,
	Lighting = {
		Ambient = Color3.fromRGB(116, 140, 146),
		OutdoorAmbient = Color3.fromRGB(112, 138, 146),
		Brightness = 1.9,
		ClockTime = 14,
		EnvironmentDiffuseScale = 0.25,
		EnvironmentSpecularScale = 0.1,
		Atmosphere = false,
		Bloom = { Intensity = 0.55, Size = 24, Threshold = 1.3 },
		ColorCorrection = { Contrast = 0.1, Saturation = 0.1 },
	},
	Cues = Cues,
	Shell = Shell,
	Break = function(folder: Folder)
		local place = Mothership.of(folder)
		if place then
			sound("SceneShipDies", place.Center.Position)
			Timeline.add(FALLS_APART, function(t)
				Mothership.fall(place, t * FALLS_APART)
			end)
		end
	end,
	Side = halve,
	Sets = Sets,
}
