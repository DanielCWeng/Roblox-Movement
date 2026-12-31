--!strict
-- We Are Live: what its rules look like, and the box of screens it is from outside. docs/v3/scenes/botez.md

local Bodies = require("../../Bodies")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Dome = require("../../Model/Dome")
local Fx = require("../../Fx/Fx")
local Look = require("./Look")
local RunService = game:GetService("RunService")
local Set = require("@self/Set")
local Sets = require("@self/Sets")
local Sounds = require("../../Sound/Sounds")
local SpotLight = require("@self/SpotLight")
local Timeline = require("../../Fx/Timeline")

type Maid = ClientTypes.Maid

local HUSH = "FreezeDance"
local BREAKS = 0.6 -- seconds

local function build(folder: Folder, center: CFrame, maid: Maid)
	local set = Set.build(folder, center, maid)
	Set.run(set, maid)
	maid:Add(function()
		Sounds.hush(HUSH, false)
		SpotLight.off(folder)
	end)
end

local function sound(set: Set.Set, name: string)
	Look.sound(name, (set.Center * CFrame.new(0, 12, 0)).Position)
end

local function thaw(set: Set.Set)
	set.Frozen = false
	Sounds.hush(HUSH, false)
	for _, panel in set.Panels do
		panel.Shout(nil)
	end
end

local Cues: { [string]: (CFrame, Folder, { [string]: any }) -> () } = {
	-- Everybody writes at once: a wave of messages from the walls over the floor.
	FirstWave = function(_, folder)
		local set = Set.of(folder)
		if not set then
			return
		end
		sound(set, "OnAir")
		for i = 1, 3 do
			Look.ring(set.Center.Position, 4, 48, 0.5 + i * 0.08, { High = 4 - i, Count = 44, Delay = i * 0.07 })
		end
		for _ = 1, 4 do
			Set.say(set, "EVERYBODY", "HI HI HI HI", Look.Brass)
		end
	end,
	VoteOpens = function(_, folder, data)
		local set = Set.of(folder)
		if set then
			sound(set, "VoteOpens")
			for _, panel in set.Panels do
				panel.Open(data.Left, data.Right, data.EndsAt)
			end
		end
	end,
	Votes = function(_, folder, data)
		local set = Set.of(folder)
		if set then
			for _, panel in set.Panels do
				panel.Share(data.Share)
			end
			Set.say(
				set,
				if data.Left then "pink_team" else "guest_team",
				"+1  +1  +1",
				if data.Left then Look.Pink else Look.Brass
			)
		end
	end,
	Rule = function(_, folder, data)
		local set = Set.of(folder)
		if not set then
			return
		end
		sound(set, "VoteEnds")
		thaw(set)
		SpotLight.off(folder)
		set.Color = if data.Side == "Left" then Look.Pink else Look.Brass
		for _, panel in set.Panels do
			panel.Rule(data.Id, data.Side)
		end
		Look.ring(set.Center.Position, 2, 50, 0.6, { High = 1.6, Count = 48, Color = set.Color })
	end,
	-- Whoever dances on when it goes quiet pays for it: the walls count, the floor goes white.
	FreezeSoon = function(_, folder, data)
		local set = Set.of(folder)
		if not set then
			return
		end
		sound(set, "FreezeSoon")
		for _, panel in set.Panels do
			panel.Shout("READY...")
		end
		task.delay(data.Seconds, function()
			if Set.of(folder) ~= set or set.Gone then
				return
			end
			set.Frozen = true
			Sounds.hush(HUSH, true)
			for _, panel in set.Panels do
				panel.Shout("FREEZE!")
			end
			task.wait(data.Hold + 0.5) -- if the word that it is over never comes
			if set.Frozen then
				thaw(set)
			end
		end)
	end,
	FreezeOver = function(_, folder, data)
		local set = Set.of(folder)
		if not set then
			return
		end
		thaw(set)
		sound(set, "FreezeOver")
		for _, id in data.Moved do
			local body = Bodies.get(id)
			if body then
				Look.column(body.Root.Position - Vector3.new(0, 3, 0), Look.Pink, 0.4)
				Fx.star(body.Root.Position + Vector3.new(0, 1, 0), 5, Look.Paper)
				Look.sound("FreezeCatches", body.Root)
			end
		end
	end,
	Light = function(_, folder, data)
		local set = Set.of(folder)
		if set and not set.Gone then
			SpotLight.to(folder, set.Center, data.At)
		end
	end,
}

-- From outside: a dark box of little screens that flicker, and the red lamp over it.
local LAMP_BLINKS = 1.2
local SHELL_RATE = 8 -- times a second the screens change; they are screens
local function shell(folder: Folder, at: CFrame, radius: number, maid: Maid): (number) -> ()
	local dome = Dome.new({
		Radius = radius,
		Rows = 5,
		Around = 20,
		Colors = { Color3.fromRGB(34, 24, 50), Color3.fromRGB(58, 42, 84) },
		Gap = 0.06,
		Material = Enum.Material.SmoothPlastic,
		Thick = 0.7,
	}, folder)
	dome.Draw(at, 1)
	Look.sound("OnAir", at.Position)
	Fx.ring(Fx.down(at.Position + Vector3.new(0, 1, 0)), radius * 3, 0.3, Look.Pink)
	Fx.dust(at.Position, radius)
	local lamps: { BasePart } = {}
	for i = 1, 4 do
		local turn = at * CFrame.Angles(0, i / 4 * math.pi * 2, 0) * CFrame.new(0, radius * 0.94, -radius * 0.62)
		lamps[i] = Sets.sign(folder, turn * CFrame.Angles(math.rad(12), 0, 0), radius / 16)
	end
	-- One band of screens lit at a time, going up like a level.
	local began, drawn = os.clock(), -1
	local link = RunService.RenderStepped:Connect(function()
		local t = os.clock() - began
		if math.floor(t * SHELL_RATE) == drawn then
			return
		end
		drawn = math.floor(t * SHELL_RATE)
		for i, part in dome.Parts do
			local high = (part.Position.Y - at.Position.Y) / radius
			local lit = high < 0.35 + 0.5 * math.abs(math.sin(t * math.pi + i * 0.05))
				and (i * 7 + math.floor(t * 4)) % 5 ~= 0
			part.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
			part.Color = if not lit
				then Color3.fromRGB(42, 30, 62)
				elseif i % 3 == 0 then Look.Teal
				elseif i % 3 == 1 then Look.Pink
				else Color3.fromRGB(96, 70, 140)
		end
		for _, lamp in lamps do
			lamp.Material = if (t / LAMP_BLINKS) % 1 < 0.6 then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end)
	maid:Add(function()
		link:Disconnect()
		Fx.squares(CFrame.lookAlong(at.Position + Vector3.new(0, radius * 0.6, 0), Vector3.yAxis), 26, 30, Look.Pink)
		Fx.star(at.Position + Vector3.new(0, radius * 0.5, 0), radius * 0.8, Look.Paper)
		Look.ring(at.Position, 2, radius * 1.5, 0.4, { High = 4, Count = 40 })
	end)
	return function(share)
		dome.Draw(at, 1, 0.25 + 0.75 * share)
		Fx.squares(CFrame.lookAlong(at.Position + Vector3.new(0, radius * 0.6, 0), Vector3.yAxis), 6, 18, Look.Teal)
	end
end

local function half(folder: Folder, origin: CFrame, side: number, maid: Maid): (number) -> ()
	local set = Set.build(folder, origin, maid, side)
	Set.run(set, maid)
	-- Where it ends stands a row of bars, as if the sound itself held the other place back.
	local seamBars: { { Part: BasePart, X: number, Index: number } } = {}
	for i = -28, 28 do
		local part =
			Build.part("Block", Vector3.new(0.9, 3, 0.5), origin, if i % 2 == 0 then Look.Pink else Look.Teal, {
				Material = Enum.Material.Neon,
				Anchored = true,
				Shadow = false,
			})
		part.Parent = folder
		table.insert(seamBars, { Part = part, X = i * 2, Index = i })
	end
	return function(seam)
		for _, tile in set.Tiles do
			tile.Part.Transparency = if (tile.At.Position.Z - seam) * side > -5 then 0 else 1
		end
		for _, bar in seamBars do
			local tall = 3 * Look.level(bar.Index, seam)
			bar.Part.Size = Vector3.new(0.9, tall, 0.5)
			bar.Part.CFrame = origin * CFrame.new(bar.X, tall / 2, seam + side * 0.3)
		end
	end
end

-- The plug is pulled: the walls go dark and everything drops.
local function falls(folder: Folder)
	local set = Set.of(folder)
	if not set then
		return
	end
	set.Gone = true
	SpotLight.off(folder)
	sound(set, "SetBreaks")
	local random = Random.new(7)
	local spins: { Vector3 } = {}
	for i in set.Parts do
		spins[i] = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-0.5, 0.5), random:NextNumber(-1, 1))
	end
	Timeline.add(BREAKS, function(t)
		for i, one in set.Parts do
			local spin = spins[i] * t * t
			one.Part.CFrame = set.Center
				* CFrame.new(0, -46 * t * t * (0.6 + math.abs(spins[i].Y)), 0)
				* one.At
				* CFrame.Angles(spin.X, spin.Y, spin.Z)
		end
	end)
end

return {
	Build = build,
	Lighting = {
		Ambient = Color3.fromRGB(150, 134, 166),
		OutdoorAmbient = Color3.fromRGB(150, 134, 166),
		Brightness = 2.2,
		ClockTime = 13,
		EnvironmentDiffuseScale = 0.1,
		EnvironmentSpecularScale = 0.1,
		Atmosphere = false,
		Bloom = { Intensity = 0.45, Size = 22, Threshold = 1.4 },
		ColorCorrection = { Contrast = 0.1, Saturation = 0.06, TintColor = Color3.fromRGB(255, 244, 250) },
	},
	Cues = Cues,
	Shell = shell,
	Break = falls,
	Side = half,
	Sets = Sets.All,
}
