--!strict
--[[
	TwoShells: a clash of two domains as everybody outside sees it: one box, half in the colours of each, with a bright seam
	that wanders with the score. Owner: CORE_KIT.
]]

local Build = require("../Model/Build")
local CharacterData = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Dome = require("../Model/Dome")
local RunService = game:GetService("RunService")
local Timeline = require("../Fx/Timeline")

local RADIUS, FLOOR = Config.Fight.Domain.ShellRadius, Config.Fight.Domain.FloorRadius
local ROWS, AROUND, SEAM = 5, 24, 26
local ROOF = 116 -- radius of the roof inside: behind everybody's landmark
local CLOSE, FALL = 0.6, 0.6 -- seconds
local FINAL = Config.Fight.Clash.FinalSeconds
local DARK = Color3.fromRGB(14, 13, 18)
local WARM = Color3.fromRGB(255, 246, 226)

local TwoShells = {}

-- The seam: an arch of light at z over a dome of this radius.
function TwoShells.arch(folder: Instance, radius: number, high: number): (at: CFrame, z: number, thick: number) -> ()
	local parts: { BasePart } = {}
	for i = 1, SEAM do
		local part = Build.part("Block", Vector3.one, CFrame.identity, WARM, {
			Material = Enum.Material.Neon,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		parts[i] = part
	end
	return function(at, z, thick)
		local r = math.sqrt(math.max(1, radius * radius - z * z)) + 0.3
		for i, part in parts do
			local angle = (i - 0.5) / SEAM * math.pi
			part.Size = Vector3.new(math.pi * r / SEAM * 1.06, high, thick)
			part.CFrame = at
				* CFrame.new(math.cos(angle) * r, math.sin(angle) * r, z)
				* CFrame.Angles(0, 0, angle + math.pi / 2)
			part.Transparency = if thick < 0.02 then 1 else 0
		end
	end
end

type Half = { Dome: Dome.Dome, Side: number }

-- What holds the two halves together, and falls apart when nobody wins.
export type Shells = {
	Struck: (seam: number) -> (), -- studs of the floor inside, away from the first one
	Fall: () -> (),
}

-- The two in their own colours. Against the same character: the paler one is the other.
local function colorsOf(characters: { string }, index: number): (Color3, Color3)
	local colors = CharacterData.get(characters[index]).Colors
	local main, ink = Build.rgb(colors.Main), Build.rgb(colors.Ink)
	if index == 2 and characters[1] == characters[2] then
		return main:Lerp(Color3.new(1, 1, 1), 0.55), ink:Lerp(main, 0.3)
	end
	return main, ink
end

-- Two whole domes in one place, each showing only its own part.
function TwoShells.build(folder: Folder, at: CFrame, characters: { string }, maid: ClientTypes.Maid): Shells
	local halves: { Half } = {}
	for i = 1, #characters do
		local main, ink = colorsOf(characters, i)
		table.insert(halves, {
			Side = if i == 1 then 1 else -1,
			Dome = Dome.new({
				Radius = RADIUS,
				Rows = ROWS,
				Around = AROUND,
				Colors = { main, ink },
				Gap = 0.02,
			}, folder),
		})
	end
	local arch = TwoShells.arch(folder, RADIUS, 2.4)
	local shown, share = 0, 0
	local function draw()
		local z = -shown / FLOOR * RADIUS * 0.92
		for _, one in halves do
			one.Dome.Draw(at, share)
			for _, part in one.Dome.Parts do
				if (at:PointToObjectSpace(part.Position).Z - z) * one.Side < 0 then
					part.Transparency = 1
				end
			end
		end
		arch(at, z, if share >= 1 then 1 else 0)
	end
	local stop = Timeline.add(CLOSE, function(t)
		share = t
		draw()
	end)
	maid:Add(function()
		stop()
	end)
	return {
		Struck = function(seam)
			local from = shown
			stop()
			stop = Timeline.add(math.max(0.2, CLOSE * (1 - share)), function(t)
				shown = from + (seam - from) * t
				share = math.max(share, t)
				draw()
			end)
		end,
		Fall = function()
			stop()
			stop = Timeline.add(FALL, function(t)
				share = 1 - t * t
				draw()
			end)
		end,
	}
end

--[[
	The same from inside: a dark roof in the colours of both over the two halves, and the seam, a line on the floor that
	goes up and over. It grows wider while the last seconds run. endsAt: server time.
]]
function TwoShells.room(folder: Folder, center: CFrame, characters: { string }, maid: ClientTypes.Maid): Shells
	local roofs: { Dome.Dome } = {}
	for i = 1, #characters do
		local main, ink = colorsOf(characters, i)
		roofs[i] = Dome.new({
			Radius = ROOF,
			Rows = ROWS,
			Around = AROUND,
			Colors = { ink:Lerp(main, 0.06), ink:Lerp(main, 0.2) },
			Thick = 2,
			Half = if i == 1 then 1 else -1,
		}, folder)
	end
	local ground = Build.part("Cylinder", Vector3.new(1, ROOF * 2.1, ROOF * 2.1), CFrame.identity, DARK, {
		Anchored = true,
		Shadow = false,
	})
	ground.CFrame = center * CFrame.new(0, -1.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
	ground.Parent = folder
	local floor = CFrame.new(0, -4, 0)
	local function roof(share: number)
		for _, one in roofs do
			one.Draw(center * floor, share)
		end
	end
	roof(1)
	local arch = TwoShells.arch(folder, ROOF - 3, 1.4)
	local line = Build.part("Block", Vector3.one, CFrame.identity, WARM, {
		Material = Enum.Material.Neon,
		Anchored = true,
		Shadow = false,
	})
	line.Parent = folder
	local goal, shown, open = 0, 0, 0
	local loop = RunService.RenderStepped:Connect(function(dt)
		shown += (goal - shown) * (1 - math.exp(-14 * dt))
		local left = (folder:GetAttribute("EndsAt") :: number? or math.huge) - workspace:GetServerTimeNow()
		local late = math.clamp(1 - left / FINAL, 0, 1)
		local wide = (0.35 + 1.5 * late) * (1 - open)
		line.Size = Vector3.new(FLOOR * 2 + 8, 0.1, math.max(0.05, wide))
		line.CFrame = center * CFrame.new(0, 0.07, shown)
		line.Transparency = if wide < 0.02 then 1 else 0
		arch(center * floor, shown, wide * 2)
	end)
	maid:Add(loop)
	return {
		Struck = function(seam)
			goal = -seam
		end,
		Fall = function()
			maid:Add(Timeline.add(FALL, function(t)
				open = t
				roof(1 - t * t)
			end))
		end,
	}
end

return TwoShells
