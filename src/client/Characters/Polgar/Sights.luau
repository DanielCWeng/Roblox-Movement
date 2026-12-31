--!strict
--[[
	Sights: on her own screen, where the cord would catch right now: two squares, one in the other, on the wall or under the roof.
	Hold to swing from there. A single small one: too low to swing from, but good to be pulled to. Nothing: nothing there.
]]

local Bodies = require("../../Bodies")
local ClientTypes = require("../../ClientTypes")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local Doubles = require("../../Scenes/Doubles")
local Grip = require("../../Control/Grip")
local Ink = require("../../Fx/Ink")
local Look = require("./Look")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Own = require("../../Control/Own")
local RunService = game:GetService("RunService")

local SIZE = 0.05 -- studs for each stud it is away, so that it stays as big on the screen
local LEAST, MOST = 0.9, 3
local GLIDE = 26 -- how quickly it goes over to the next place

local Sights = {}

-- Is there a cord to throw?
local function isReady(): boolean
	local body = Own.Body
	if not body or not Own.canAct() then
		return false
	end
	for i, id in Own.Slots do
		if Grip.rulesOf(`Skill{i}`) then
			local key = MoveClass.cooldownKey(body.Character, id)
			return Cooldowns.isReady(Own.Cooldowns, key, Own.time()) and Own.Locked[key] == nil
		end
	end
	return false
end

function Sights.wear(model: Model, colors: ClientTypes.CostumeColors, maid: ClientTypes.Maid)
	local outer: Ink.Shape?, inner: Ink.Shape?
	local at: Vector3?
	local age = 0
	local function drop()
		if outer and inner then
			Ink.release(outer)
			Ink.release(inner)
		end
		outer, inner, at = nil, nil, nil
	end
	maid:Add(drop)
	maid:Connect(RunService.RenderStepped, function(dt: number)
		local mine = Bodies.mine()
		local grip = if mine
				and mine.Model == model
				and not Doubles.isCovered(mine)
				and isReady()
			then Grip.now()
			else nil
		if not grip then
			drop()
			return
		end
		local big = outer or Ink.frame({ Color = Look.Paper, Material = Enum.Material.Neon })
		local small = inner or Ink.frame({ Color = colors.Accent, Material = Enum.Material.Neon })
		age = if outer then age else 0
		outer, inner = big, small
		age += dt
		local from = at or grip.At
		local now = from:Lerp(grip.At, 1 - math.exp(-GLIDE * dt))
		at = now
		local eye = workspace.CurrentCamera.CFrame.Position
		local away = (now - eye).Magnitude
		-- In front of the wall, not in it.
		local place = CFrame.lookAt(now + (eye - now).Unit * math.min(1, away / 4), eye)
		local size = math.clamp(away * SIZE, LEAST, MOST)
		local lands = 1 + 0.6 * math.max(0, 1 - age / 0.12)
		if grip.Swings then
			big.Place(place * CFrame.Angles(0, 0, math.pi / 4), size * lands, size * 0.1)
			small.Place(place * CFrame.Angles(0, 0, math.pi / 4), size * 0.42, size * 0.13)
		else
			big.Place(place, size * 0.45 * lands, size * 0.08)
			small.Place(place, 0.02, 0.02)
		end
	end)
end

return Sights
