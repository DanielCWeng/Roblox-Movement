--!strict
-- One Plus Zero: the hall of moves, what its clocks do, and the black glass it is from outside. docs/v3/scenes/hikaru.md

local Bodies = require("../../Bodies")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Clocks = require("@self/Clocks")
local Dial = require("@self/Dial")
local Digits = require("../../Model/Digits")
local Dome = require("../../Model/Dome")
local Fx = require("../../Fx/Fx")
local Hall = require("@self/Hall")
local Look = require("./Look")
local RunService = game:GetService("RunService")
local Sets = require("@self/Sets")
local Timeline = require("../../Fx/Timeline")

type Maid = ClientTypes.Maid

local GLASS, GLASS_EDGE = Color3.fromRGB(8, 11, 18), Color3.fromRGB(20, 30, 42)
local HAND_BITS = 9 -- pieces of the hand that lies on the dome
local SWEEP = math.rad(66) -- per second

local function build(folder: Folder, center: CFrame, maid: Maid)
	local hall = Hall.build(folder, center, maid)
	Clocks.run(maid, function(lowest)
		Hall.run(hall, lowest, os.clock())
	end)
end

local function feetOf(id: number): Vector3?
	local body = Bodies.get(id)
	return body and body.Root.Position - Vector3.new(0, 3, 0)
end

local Cues: { [string]: (CFrame, Folder, { [string]: any }) -> () } = {
	Press = function(_, _, data)
		Clocks.press(data.Fighter)
		local body = Bodies.get(data.Fighter)
		if body then
			Look.sound("ClockPress", body.Root, { Volume = if body.IsLocal then 0.8 else 0.4 })
		end
	end,
	-- Too long without a move: the turn is lost.
	Idle = function(_, _, data)
		Clocks.note(data.Fighter, "TURN LOST", data.Seconds + 0.3)
		local feet = feetOf(data.Fighter)
		if feet then
			Fx.ring(Fx.down(feet + Vector3.new(0, 0.3, 0)), 12, 0.25, Look.Amber)
			Fx.squares(CFrame.lookAlong(feet, Vector3.yAxis), 8, 10, Look.Amber)
			Look.sound("ClockIdle", feet)
		end
	end,
	Flag = function(_, folder, data)
		Clocks.note(data.Fighter, "FLAG", data.Seconds)
		local hall, feet = Hall.of(folder), feetOf(data.Fighter)
		if hall then
			Dial.fall(hall.Dial, os.clock())
		end
		if feet then
			Fx.star(feet + Vector3.new(0, 3.4, 0), 7, Look.Amber)
			Fx.ring(Fx.down(feet + Vector3.new(0, 0.3, 0)), 22, 0.35, Look.Amber)
			Fx.crack(feet, 9)
			Fx.squares(CFrame.lookAlong(feet, Vector3.yAxis), 18, 20, Look.Amber)
			Look.sound("FlagFalls", feet)
		end
	end,
}

-- One giant second hand that lies on the dome and goes round and round it, and the twelve marks at its foot.
local function handOf(folder: Folder, at: CFrame, radius: number): (turn: number, share: number) -> ()
	local function glow(size: Vector3, color: Color3): BasePart
		local part = Build.part("Block", size, at, color, {
			Material = Enum.Material.Neon,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		return part
	end
	local out = radius + 0.7
	local long = out * math.pi / 2 / HAND_BITS * 1.06
	local bits: { BasePart } = {}
	for i = 1, HAND_BITS do
		bits[i] = glow(Vector3.new(0.9 - i * 0.05, 0.3, long), Look.Mint)
	end
	local tail = glow(Vector3.new(1.5, 0.35, long * 0.8), Look.Mint)
	local hub = Build.part("Ball", Vector3.one * 2.4, at * CFrame.new(0, out, 0), Look.Amber, {
		Material = Enum.Material.Neon,
		Anchored = true,
		Shadow = false,
	})
	hub.Parent = folder
	for i = 1, 12 do
		local mark = glow(Vector3.new(if i % 3 == 0 then 1 else 0.5, if i % 3 == 0 then 3.4 else 2, 0.4), Look.Paper)
		mark.CFrame = at * CFrame.Angles(0, i / 12 * math.pi * 2, 0) * CFrame.new(0, 2.6, -out)
	end
	return function(turn, share)
		local round = at * CFrame.Angles(0, -turn, 0)
		for i, bit in bits do
			local tip = (i - 0.5) / HAND_BITS
			bit.CFrame = round * CFrame.Angles(-tip * math.pi / 2, 0, 0) * CFrame.new(0, out, 0)
			bit.Transparency = if tip <= share then 0 else 1
		end
		tail.CFrame = round * CFrame.Angles(0.5 / HAND_BITS * math.pi / 2, 0, 0) * CFrame.new(0, out, 0)
	end
end

-- It isn't built, it is there: on the slap, whole and shining.
local function shell(folder: Folder, at: CFrame, radius: number, maid: Maid): (number) -> ()
	local dome = Dome.new({
		Radius = radius,
		Rows = 6,
		Around = 24,
		Colors = { GLASS, GLASS_EDGE },
		Gap = 0.008,
		Material = Enum.Material.SmoothPlastic, -- glass takes on the colour of the sky
		Thick = 0.6,
	}, folder)
	for _, part in dome.Parts do
		part.Reflectance = 0.07
	end
	dome.Draw(at, 1)
	local hand = handOf(folder, at, radius)
	Look.sound("DomeShuts", at.Position)
	Fx.ring(Fx.down(at.Position + Vector3.new(0, 1, 0)), radius * 3, 0.3, Look.Mint)
	Fx.dust(at.Position, radius)
	-- Over the hub: how much time the lowest of them has left.
	local digits = Digits.new(2, 5, Look.Paper, folder, Color3.fromRGB(24, 40, 48), Look.Night)
	local began = os.clock()
	local link = RunService.RenderStepped:Connect(function()
		local t = os.clock() - began
		hand(t * SWEEP, math.clamp(t / 0.12, 0, 1))
		local over = at.Position + Vector3.new(0, radius + 5.4, 0)
		local eye = workspace.CurrentCamera.CFrame.Position
		local lowest = Clocks.lowest()
		if lowest then
			digits:Tint(if lowest <= 10 then Look.Amber else Look.Paper)
		end
		digits:Show(lowest or 0, if lowest then CFrame.lookAt(over, Vector3.new(eye.X, over.Y, eye.Z)) else nil)
	end)
	local function shards(count: number, speed: number)
		local up = CFrame.lookAlong(at.Position + Vector3.new(0, radius * 0.6, 0), Vector3.yAxis)
		Fx.squares(up, count, speed, GLASS_EDGE)
	end
	maid:Add(function()
		link:Disconnect()
		shards(26, 30)
		-- Time is up: gone in one frame, and a flash along the ground where it stood.
		Fx.star(at.Position + Vector3.new(0, radius * 0.5, 0), radius * 0.9, Look.Mint)
		Fx.ring(Fx.down(at.Position + Vector3.new(0, 0.4, 0)), radius * 2.6, 0.35, Look.Amber)
		Fx.dust(at.Position, radius)
	end)
	return function(share)
		dome.Draw(at, 1, 0.25 + 0.75 * share)
		shards(6, 18)
	end
end

local function halve(folder: Folder, origin: CFrame, side: number, maid: Maid): (number) -> ()
	local hall = Hall.build(folder, origin, maid, side)
	local link = RunService.RenderStepped:Connect(function()
		Hall.run(hall, 60 - os.clock() * 6 % 60, os.clock())
	end)
	maid:Add(function()
		link:Disconnect()
	end)
	-- The seam on his side is a ruler of light: long marks and short ones, like the edge of a dial.
	local marks: { { Part: BasePart, At: CFrame } } = {}
	for i = -30, 30 do
		local long = if i % 5 == 0 then 5 else 2
		local part = Build.part("Block", Vector3.new(if i % 5 == 0 then 0.5 else 0.22, 0.1, long), origin, Look.Mint, {
			Material = Enum.Material.Neon,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		table.insert(marks, { Part = part, At = CFrame.new(i * 2.1, 0.06, side * long / 2) })
	end
	return function(seam)
		Hall.cut(hall, seam)
		for _, one in marks do
			one.Part.CFrame = origin * CFrame.new(0, 0, seam) * one.At
		end
	end
end

return {
	Build = build,
	Lighting = {
		Ambient = Color3.fromRGB(150, 164, 176),
		OutdoorAmbient = Color3.fromRGB(150, 164, 176),
		Brightness = 1.7,
		ClockTime = 14,
		EnvironmentDiffuseScale = 0.1,
		EnvironmentSpecularScale = 0.1,
		Atmosphere = false,
		Bloom = { Intensity = 0.55, Size = 26, Threshold = 1.3 },
		ColorCorrection = { Contrast = 0.1, Saturation = 0.05 },
	},
	Cues = Cues,
	Shell = shell,
	Break = function(folder: Folder)
		local hall = Hall.of(folder)
		if hall then
			Look.sound("FlagFalls", hall.Center.Position)
			Timeline.add(0.6, function(t)
				Hall.fall(hall, t * 0.6)
			end)
		end
	end,
	Side = halve,
	Sets = Sets,
}
