--!strict
-- Versus the World, shot by shot. The bubbles are in the world for everybody; only the colour belongs to the scene's camera.

local Air = require("../../../Scenes/Air")
local Bodies = require("../../../Bodies")
local Chat = require("../Chat")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Props = require("./Props")
local Quality = require("../../../Fx/Quality")

type Stage = ClientTypes.Stage

local GREY = "Awakening"
local GREYISH, BRASS = Color3.fromRGB(196, 190, 204), Color3.fromRGB(255, 205, 104)

local function drain(stage: Stage, seconds: number)
	if stage.Close and not stage.Memory.Grey then
		stage.Memory.Grey = true
		Fx.tint(GREY, { Saturation = -1, Brightness = -0.06, Contrast = 0.12 }, seconds)
		stage.SceneMaid:Add(function()
			Fx.tint(GREY, nil, 0.25)
		end)
	end
end

local function headInHands(stage: Stage)
	drain(stage, 0.35)
	stage:Pose(1, "Blunder")
	stage:Rim(1, GREYISH, { Side = -1 })
	stage:Focus(6.5, 2.5, 0.6)
	Air.motes(
		stage,
		Vector3.new(0, 4, 0),
		Vector3.new(9, 7, 9),
		{ Wind = Vector3.new(0.1, -0.5, 0), Color = GREYISH, Size = 0.07 }
	)
	stage:Sound("SceneNote", 0.1)
end

-- One, and it comes down slowly, like a leaf.
local function oneMessage(stage: Stage)
	drain(stage, 0.1)
	stage:Pose(1, "Blunder", { From = 0.6 })
	stage:Rim(1, GREYISH, { Side = 1 })
	stage:Focus(6, 1.6, 0.8)
	stage:Sound("ScenePop", 0.12)
	local bubble = Chat.take("get up", Props.Cream)
	stage.Maid:Add(function()
		Chat.give(bubble)
	end)
	stage:Each(function(t)
		local u = Props.smooth(t / 0.5)
		local at = Vector3.new(1.9 - 0.5 * u + 0.25 * math.sin(t * 7) * (1 - u), 6.6 - 1.5 * u, -1)
		bubble.Place(stage.Origin * at, 0.62 * Props.over(t / 0.14), 0)
	end)
end

local function everybody(stage: Stage)
	drain(stage, 0.05)
	stage:Pose(1, "Lifted")
	stage:Rim(1, Chat.Lilac, { Side = 1, At = stage.Seconds * 0.45 })
	stage:Shake(stage.Seconds * 0.55, Vector3.new(0, 0.12, 0), 0.4, 1.5)
	Air.motes(stage, Vector3.new(0, 6, 0), Vector3.new(16, 14, 16), {
		Wind = Vector3.new(0, 11, 0),
		Color = Chat.Lilac,
		Glow = true,
		Count = 50,
		Size = 0.12,
	})
	stage:Once(0, function()
		Fx.crack(stage.Origin.Position, 6)
	end)
	stage:Sound("SceneRoar", 0.1)
	for i = 0, 5 do
		stage:Sound("ScenePop", 0.05 + 0.5 * (i / 5) ^ 0.6)
	end
	local share = Quality.limits().Detail
	local fliers = Props.swarm(math.ceil(44 * share), math.ceil(110 * share), stage.Maid)
	local random = Random.new(64)
	local paths = {}
	for i = 1, #fliers do
		paths[i] = {
			Born = (i / #fliers) ^ 0.6 * stage.Seconds * 0.92 - 0.15,
			Turn = random:NextNumber(0, math.pi * 2),
			Far = random:NextNumber(11, 24),
			High = random:NextNumber(-1, 9),
			Size = random:NextNumber(0.5, 0.95),
		}
	end
	local colored = false
	stage:Each(function(t)
		if stage.Close and not colored and t > stage.Seconds * 0.45 then
			colored = true
			Fx.tint(GREY, { Saturation = 0.12 }, stage.Seconds * 0.5)
		end
		for i, path in paths do
			local u = math.clamp((t - path.Born) / 0.55, 0, 1)
			local out = path.Far * (1 - u) ^ 1.3 + 1.6
			local angle = path.Turn + u * 3.4
			local high = path.High + (5 - path.High) * u + 1.5 * t
			local at = Vector3.new(math.cos(angle) * out, math.max(0.6, high), math.sin(angle) * out)
			fliers[i].Place(stage.Origin * at, path.Size * math.min(1, u * 6), if u <= 0 or u >= 1 then 1 else 0)
		end
	end)
end

local LANDS = 0.12

local function ladiesAndGentlemen(stage: Stage)
	stage:Impact(LANDS, Impacts.lands(Vector3.new(0, 0.6, 0)))
	stage:Pose(1, "LandsWide")
	stage:Shake(LANDS, Vector3.new(0, 0.8, 0), 0.4, -2)
	stage:Rim(1, BRASS, { Side = -1, At = LANDS })
	Air.shatter(stage, LANDS, Vector3.zero, 6, { Lift = 4, Count = 14 })
	Air.dust(stage, LANDS, Vector3.zero, 8, { Color = Chat.Lilac, Count = 12, Size = 0.9, Up = 0.3 })
	Air.shock(stage, LANDS, Vector3.new(0, 0.4, 0), 15, BRASS)
	stage:Sound("SceneCheer", LANDS)
	local share = Quality.limits().Detail
	local fliers = Props.swarm(math.ceil(26 * share), math.ceil(60 * share), stage.Maid)
	local halo = Props.halo(stage.Folder, stage.Maid)
	local hit = false
	stage:Each(function(t)
		local own = stage.Cast[1]
		local floor = stage.Origin
		if not stage.Close and own and Bodies.get(own.Id) then
			floor = own.Root.CFrame * CFrame.new(0, -3, 0)
		end
		if t >= LANDS and not hit then
			hit = true
			Fx.crack(floor.Position, 9)
			Fx.ring(Fx.down(floor.Position + Vector3.new(0, 0.4, 0)), 30, 0.4, Chat.Lilac)
			Fx.dust(floor.Position, 8)
		end
		local since = t - LANDS
		for i, flier in fliers do
			local angle = i / #fliers * math.pi * 2 * 5
			local u = math.clamp(since / 0.6, 0, 1)
			local out = 2 + (15 + i % 5 * 2) * (1 - (1 - u) ^ 2.4)
			local at = Vector3.new(math.cos(angle) * out, 1.4 + (i % 7) * 0.8 + u * 1.5, math.sin(angle) * out)
			flier.Place(floor * at, 0.85, if since <= 0 then 1 else math.clamp((u - 0.6) / 0.4, 0, 1))
		end
		halo(floor * CFrame.new(0, 5.7, 1.8), 3.3, math.clamp(Props.over(since / 0.16), 0, 1))
	end)
end

return {
	["Head in hands"] = headInHands,
	["One message"] = oneMessage,
	Everybody = everybody,
	["Ladies and gentlemen"] = ladiesAndGentlemen,
}
