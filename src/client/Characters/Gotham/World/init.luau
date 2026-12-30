--!strict
-- Guess the Rating: his studio, what its rules look like, and the box it is from outside. Staging: docs/v3/scenes/gotham.md

local Bodies = require("../../Bodies")
local Build = require("../../Model/Build")
local Chat = require("./Chat")
local ClientTypes = require("../../ClientTypes")
local Digits = require("../../Model/Digits")
local Dome = require("../../Model/Dome")
local Fx = require("../../Fx/Fx")
local Ratings = require("@self/Ratings")
local Rook = require("./Rook")
local RunService = game:GetService("RunService")
local Sets = require("@self/Sets")
local Sounds = require("../../Sound/Sounds")
local Studio = require("@self/Studio")
local Timeline = require("../../Fx/Timeline")

type Maid = ClientTypes.Maid

local PURPLE, INK = Color3.fromRGB(96, 68, 160), Color3.fromRGB(38, 26, 66)
local LEAN_PER_POINT = 1 / 100
local PALMS_BELOW = 600
local TALK_SECONDS = 0.45

local function build(folder: Folder, center: CFrame, maid: Maid)
	local studio = Studio.build(folder, center, maid)
	local lean, talked = 0, 0
	Ratings.run(maid, function(lowest)
		local wanted = math.max(0, 2000 - lowest) * LEAN_PER_POINT
		lean += (wanted - lean) * 0.12
		Studio.lean(studio, lean)
		Studio.mood(studio, lowest >= PALMS_BELOW)
	end)
	local link = RunService.Heartbeat:Connect(function()
		if os.clock() - talked > TALK_SECONDS then
			talked = os.clock()
			Studio.talk(studio)
		end
	end)
	maid:Add(function()
		link:Disconnect()
	end)
end

local function feetOf(id: number): Vector3?
	local body = Bodies.get(id)
	return body and body.Root.Position - Vector3.new(0, 3, 0)
end

local Cues: { [string]: (CFrame, Folder, { [string]: any }) -> () } = {
	Rating = function(_, folder, data)
		Ratings.note(data.Fighter, data.Change, data.Why)
		local body = Bodies.get(data.Fighter)
		if body then
			local loud = if body.IsLocal then 1 else 0.45
			local name = if data.Change < 0 then "RatingFalls" else "RatingClimbs"
			Sounds.play(name, body.Root, { Character = "Gotham", Volume = loud })
		end
		local studio = Studio.of(folder)
		if studio then
			Studio.flash(studio, math.ceil(math.abs(data.Change) / 8))
		end
	end,
	Bottom = function(_, folder, data)
		local studio, feet = Studio.of(folder), feetOf(data.Fighter)
		if studio then
			Studio.say(studio, "300?!", 2.5)
		end
		if feet then
			Fx.ring(Fx.down(feet + Vector3.new(0, 0.3, 0)), 20, 0.35, Chat.Lilac)
			Fx.squares(CFrame.lookAlong(feet, Vector3.yAxis), 16, 16, Chat.Cream)
			Sounds.play("CrowdGasp", feet, { Character = "Gotham" })
		end
	end,
	Reveal = function(_, folder, data)
		local studio, feet = Studio.of(folder), feetOf(data.Fighter)
		if studio then
			Studio.say(studio, "THREE HUNDRED?!", 2)
		end
		if feet then
			local at = CFrame.new(feet)
			Fx.crack(feet, 12)
			Rook.squareDust(feet, 12)
			Rook.topple(Rook.make(9), at, 9, 0.35, 0.9)
			Fx.impact(CFrame.lookAlong(feet + Vector3.new(0, 1.5, 0), Vector3.yAxis), "Heavy", Rook.Brass)
			Sounds.play("RookFalls", feet, { Character = "Gotham" })
		end
	end,
}

-- A box of violet boards with light in its seams, and the lamp on top. Struck, it loses its boards one after another.
local function shell(folder: Folder, at: CFrame, radius: number, maid: Maid): (number) -> ()
	local dome = Dome.new({
		Radius = radius,
		Rows = 5,
		Around = 20,
		Colors = { PURPLE, INK },
		Gap = 0.05,
		Thick = 0.7,
	}, folder)
	local core = Build.part("Ball", Vector3.one * (radius * 2 - 1.2), at, Chat.Lilac, {
		Material = Enum.Material.Neon,
		Transparency = 1,
		Anchored = true,
		Shadow = false,
	})
	core.Parent = folder
	local lamps = Instance.new("Folder")
	lamps.Parent = folder
	local kept = 1
	maid:Add(Timeline.add(0.5, function(t)
		dome.Draw(at, t, kept)
	end, function()
		if not folder.Parent then
			return
		end
		core.Transparency = 0.1
		dome.Draw(at, 1, kept)
		Fx.dust(at.Position, radius)
		for side = 0, 1 do
			Studio.lamp(lamps, at * CFrame.new(0, radius + 1.6, 0) * CFrame.Angles(0, side * math.pi, 0), 0.8)
		end
		Sounds.play("LidShuts", at.Position, { Character = "Gotham" })
	end))
	-- Over the lamp: how low the lowest of them has fallen.
	local digits = Digits.new(4, 2.6, Chat.Cream, folder, Color3.fromRGB(52, 38, 84), INK)
	local link = RunService.RenderStepped:Connect(function()
		local lowest = Ratings.lowest()
		local over = at.Position + Vector3.new(0, radius + 5.4, 0)
		local eye = workspace.CurrentCamera.CFrame.Position
		local here = if lowest and core.Transparency < 1
			then CFrame.lookAt(over, Vector3.new(eye.X, over.Y, eye.Z))
			else nil
		digits:Show(lowest or 0, here)
	end)
	maid:Add(function()
		link:Disconnect()
		Fx.squares(CFrame.lookAlong(at.Position + Vector3.new(0, radius * 0.6, 0), Vector3.yAxis), 26, 30, PURPLE)
	end)
	return function(share)
		kept = 0.25 + 0.75 * share
		dome.Draw(at, 1, kept)
		Fx.squares(CFrame.lookAlong(at.Position + Vector3.new(0, radius * 0.6, 0), Vector3.yAxis), 6, 18, PURPLE)
	end
end

local function halve(folder: Folder, origin: CFrame, side: number, maid: Maid): (number) -> ()
	local studio = Studio.build(folder, origin, maid, side)
	-- The seam on his side is a row of empty window frames, lying on the floor.
	local frames: { { Part: BasePart, At: CFrame } } = {}
	for i = -5, 5 do
		for _, bar in { { 0, 0.6, 11, 0.3 }, { 0, 4.6, 11, 0.3 }, { 5.35, 2.6, 0.3, 4.3 }, { -5.35, 2.6, 0.3, 4.3 } } do
			local part = Build.part("Block", Vector3.new(bar[3], 0.1, bar[4]), CFrame.identity, Chat.Lilac, {
				Material = Enum.Material.Neon,
				Anchored = true,
				Shadow = false,
			})
			part.Parent = folder
			table.insert(frames, { Part = part, At = CFrame.new(i * 11.5 + bar[1], 0.05, side * bar[2]) })
		end
	end
	return function(seam)
		Studio.cut(studio, side, seam)
		for _, one in frames do
			one.Part.CFrame = origin * CFrame.new(0, 0, seam) * one.At
		end
	end
end

return {
	Build = build,
	Lighting = {
		Ambient = Color3.fromRGB(176, 158, 206),
		OutdoorAmbient = Color3.fromRGB(170, 150, 204),
		Brightness = 2.2,
		ClockTime = 14,
		EnvironmentDiffuseScale = 0.2,
		EnvironmentSpecularScale = 0.2,
		Atmosphere = false,
		Bloom = { Intensity = 0.5, Size = 22, Threshold = 1.4 },
		ColorCorrection = { Contrast = 0.08, Saturation = 0.08 },
	},
	Cues = Cues,
	Shell = shell,
	Break = function(folder: Folder)
		local studio = Studio.of(folder)
		if studio then
			Timeline.add(0.6, function(t)
				Studio.fall(studio, t * 0.6)
			end)
		end
	end,
	Side = halve,
	Sets = Sets,
}
