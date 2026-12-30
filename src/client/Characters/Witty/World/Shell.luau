--!strict
--[[
	The Mothership as everybody outside sees it: a small saucer stands still over the place, and its light is the dome, thin as
	a soap bubble. It crackles all the time; every blow from outside puts more of it out.
]]

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Dome = require("../../../Model/Dome")
local Fx = require("../../../Fx/Fx")
local Paint = require("../Paint")
local RunService = game:GetService("RunService")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")

local NEON = Enum.Material.Neon
local THIN = 0.62 -- how clear its boards are
local OPENS = 0.5 -- seconds
local OVER = 15 -- studs from the top of the dome to the saucer
local BOB, TURN = 0.8, 0.5

return function(folder: Folder, at: CFrame, radius: number, maid: ClientTypes.Maid): (number) -> ()
	local dome = Dome.new({
		Radius = radius,
		Rows = 5,
		Around = 20,
		Colors = { Paint.Green, Paint.Leaf },
		Gap = 0.07,
		Thick = 0.3,
		Material = NEON,
	}, folder)
	local saucer = {}
	local function part(shape: Build.Shape, size: Vector3, place: CFrame, color: Color3, neon: boolean?)
		local made = Build.part(shape, size, at, color, {
			Material = if neon then NEON else nil,
			Anchored = true,
			Shadow = false,
		})
		made.Parent = folder
		table.insert(saucer, { Part = made, At = place })
	end
	local lying = Build.turn(0, 0, 90)
	part("Cylinder", Vector3.new(1.2, 27, 27), CFrame.new(0, 0, 0) * lying, Color3.fromRGB(66, 72, 128))
	part("Cylinder", Vector3.new(1.6, 20, 20), CFrame.new(0, -1, 0) * lying, Color3.fromRGB(42, 46, 92))
	part("Cylinder", Vector3.new(2, 15, 15), CFrame.new(0, 1.2, 0) * lying, Color3.fromRGB(92, 100, 160))
	part("Ball", Vector3.new(11, 9, 11), CFrame.new(0, 2, 0), Paint.Ghost, true)
	part("Cylinder", Vector3.new(0.4, 9, 9), CFrame.new(0, -1.9, 0) * lying, Paint.Window, true)
	for i = 1, 14 do
		local turn = CFrame.Angles(0, i / 14 * math.pi * 2, 0)
		part(
			"Block",
			Vector3.new(1.9, 1.3, 1.9),
			turn * CFrame.new(0, -0.2, -13.2),
			if i % 2 == 0 then Paint.Window else Paint.Indigo,
			i % 2 == 0
		)
	end
	-- From its belly to the ground: narrow above, as wide as the dome below.
	local rays: { BasePart } = {}
	for i = 1, 3 do
		local ray = Build.part("Cylinder", Vector3.one, at, if i == 1 then Paint.Window else Paint.Green, {
			Material = NEON,
			Transparency = 1,
			Anchored = true,
			Shadow = false,
		})
		ray.Parent = folder
		rays[i] = ray
	end

	local share, kept, hurt, flicker = 0, 1, 0, 0
	local random = Random.new()
	maid:Add(Timeline.add(OPENS, function(t)
		share = t
	end, function()
		if folder.Parent then
			Sounds.play("ShellCrackles", at.Position, { Character = "Witty" })
		end
	end))
	maid:Add(RunService.Heartbeat:Connect(function(dt: number)
		hurt = math.max(0, hurt - dt * 2.5)
		flicker = if random:NextNumber() < dt * (3 + 14 * (1 - kept)) then 1 else flicker * math.exp(-14 * dt)
		dome.Draw(at, share, kept)
		for i, board in dome.Parts do
			if board.Transparency < 1 then
				local spark = if flicker > 0.4 and i % 7 == math.floor(os.clock() * 11) % 7 then 0.4 else 0
				board.Transparency = math.clamp(THIN - spark + 0.25 * hurt, 0.05, 0.98)
			end
		end
		local time = os.clock()
		local shake = hurt * math.sin(time * 40) * 0.1
		local place = at
			* CFrame.new(0, radius + OVER * share + BOB * math.sin(time * 1.4), 0)
			* CFrame.Angles(shake + 0.2 * (1 - kept), time * TURN, shake)
		for _, one in saucer do
			one.Part.CFrame = place * one.At
		end
		for i, ray in rays do
			local top, wide = radius + OVER * share - 2, ({ 2.6, 5.4, 8.6 })[i]
			ray.Size = Vector3.new(top, wide * 2, wide * 2)
			ray.CFrame = at * CFrame.new(0, top / 2, 0) * lying
			ray.Transparency = 1 - share * kept * (0.4 - 0.1 * i) * (1 - 0.5 * flicker)
		end
	end))
	maid:Add(function()
		Fx.squares(CFrame.lookAlong(at.Position + Vector3.new(0, radius * 0.6, 0), Vector3.yAxis), 24, 28, Paint.Green)
	end)
	return function(left)
		kept, hurt, flicker = 0.25 + 0.75 * left, 1, 1
		Fx.squares(CFrame.lookAlong(at.Position + Vector3.new(0, radius * 0.6, 0), Vector3.yAxis), 6, 18, Paint.Green)
	end
end
