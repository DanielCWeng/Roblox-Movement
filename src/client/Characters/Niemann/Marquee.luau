--!strict
--[[
	Marquee: light bulbs in rows and rings, his sign for "look here". The ring behind him when he is awakened has twelve; as
	many are lit as the attribute "Bulbs" says, so everybody sees how long he still leads.
]]

local Build = require("../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../ClientTypes")

local BULBS = (Characters.get("Niemann").Awakening.Params :: any).Bulbs :: number
local RADIUS = 2.5
local LIT, DARK = Color3.fromRGB(255, 218, 120), Color3.fromRGB(74, 56, 92)
local FRAME = Color3.fromRGB(52, 30, 96)
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic

local Marquee = {}

Marquee.Lit, Marquee.Dark = LIT, DARK

-- One bulb, on or off. glow: 0 to 1, for the running light.
function Marquee.light(bulb: BasePart, on: boolean, glow: number?)
	bulb.Material = if on then NEON else SMOOTH
	bulb.Color = if on then LIT:Lerp(Color3.fromRGB(255, 246, 214), glow or 0) else DARK
end

-- Places on a rectangle's edge, evenly spaced, clockwise from the upper left corner.
function Marquee.edge(width: number, height: number, spacing: number): { CFrame }
	local across, down = math.max(1, math.round(width / spacing)), math.max(1, math.round(height / spacing))
	local places: { CFrame } = {}
	for i = 0, across - 1 do
		table.insert(places, CFrame.new(-width / 2 + width * i / across, height / 2, 0))
	end
	for i = 0, down - 1 do
		table.insert(places, CFrame.new(width / 2, height / 2 - height * i / down, 0))
	end
	for i = 0, across - 1 do
		table.insert(places, CFrame.new(width / 2 - width * i / across, -height / 2, 0))
	end
	for i = 0, down - 1 do
		table.insert(places, CFrame.new(-width / 2, -height / 2 + height * i / down, 0))
	end
	return places
end

-- The ring: a hoop of twelve short pieces with a bulb on every joint. Clockwise from the top, seen from behind him.
function Marquee.ring(radius: number, size: number): Model
	local parts: { BasePart } = {}
	local length = 2 * radius * math.sin(math.pi / BULBS) + 0.06
	for i = 1, BULBS do
		local spin = CFrame.Angles(0, 0, -(i - 1) / BULBS * math.pi * 2)
		local half = CFrame.Angles(0, 0, -(i - 0.5) / BULBS * math.pi * 2)
		local hoop = Vector3.new(length, size * 0.42, size * 0.3)
		table.insert(
			parts,
			Build.part(
				"Block",
				hoop,
				half * CFrame.new(0, radius * math.cos(math.pi / BULBS), 0),
				FRAME,
				{ Shadow = false }
			)
		)
		table.insert(
			parts,
			Build.part("Ball", Vector3.one * size, spin * CFrame.new(0, radius, 0), LIT, {
				Material = NEON,
				Name = "Bulb" .. i,
				Shadow = false,
			})
		)
	end
	return Build.model("Marquee", parts)
end

-- Lights the first so many bulbs of a ring. running: which one is brighter just now, 0 for none.
function Marquee.show(ring: Instance, lit: number, running: number?)
	for i = 1, BULBS do
		local bulb = ring:FindFirstChild("Bulb" .. i)
		if bulb then
			Marquee.light(bulb :: BasePart, i <= lit, if running and running % 4 == i % 4 then 1 else 0)
		end
	end
end

-- Hangs one behind his shoulders.
function Marquee.behind(body: ClientTypes.Body): Model
	local ring = Marquee.ring(RADIUS, 0.42)
	Build.attach(ring, body.Model:FindFirstChild("UpperTorso") :: BasePart, CFrame.new(0, 0.7, 1.35))
	body.Maid:Add(ring)
	local lit = body.Model:GetAttribute("Bulbs")
	Marquee.show(ring, if type(lit) == "number" then lit else BULBS)
	return ring
end

return Marquee
