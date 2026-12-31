--!strict
--[[
	What several of her scenes need: a cow that does as she is told, for a change; the saddle; and her mother, who is in no cast the
	server sends and joins it here under a number of her own, so that she can be posed and placed like everybody else.
]]

local Air = require("../../../Scenes/Air")
local Bodies = require("../../../Bodies")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Costumes = require("../../../Model/Costumes")
local CowBody = require("../Cow/Body")
local Hair = require("../Hair")
local Look = require("../Look")
local Moves = require("../Cow/Moves")
local Pool = require("../../../Fx/Pool")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

-- where: the floor under her in the scene's coordinates; speed: studs per second her legs go; up: studs off the floor.
export type Step = { At: CFrame, Pose: any?, Speed: number?, Up: number?, Lids: number? }

local Props = {}

Props.MOTHER = 9 -- her place in the cast
Props.FACING = CFrame.Angles(0, math.pi, 0)
Props.AWAY = CFrame.new(0, -60, 0)
Props.Evening = { Brightness = 0, Contrast = 0.12, Saturation = 0.1, TintColor = Color3.fromRGB(255, 242, 224) }

--[[
	A cow for this shot. draw(t) says where she is and what she does; nil: she isn't there. Only for whoever is in the scene: from
	outside one sees the real one.
]]
function Props.cow(stage: Stage, options: CowBody.Options, draw: (t: number) -> Step?)
	if not stage.Close then
		return
	end
	local cow = CowBody.new(stage.Folder, stage.Maid, options)
	local phase, last = 0, 0
	stage:Each(function(t)
		local step = draw(t)
		if not step then
			cow.Place(Pool.Away, {})
			return
		end
		local speed = step.Speed or 0
		phase = (phase + (t - last) * speed / Moves.stride(speed)) % 1
		last = t
		local pose = Moves.gait(speed, phase, t, true)
		if step.Pose then
			pose = Moves.blend(pose, step.Pose, 1)
		end
		cow.Lids(step.Lids or 0.55)
		cow.Place(stage.Origin * step.At * CFrame.new(0, step.Up or 0, 0), pose)
	end)
end

function Props.hers(): CowBody.Options
	return { Cloth = Look.Sky, Bell = true }
end

-- In the saddle: her pose and the cow's act of the same name, at the same place.
function Props.ride(stage: Stage, pose: string, options: ClientTypes.PoseOptions?, where: ((t: number) -> CFrame)?)
	local o: ClientTypes.PoseOptions = options or {}
	stage:Pose(1, pose .. ":Riding", o)
	Props.cow(stage, Props.hers(), function(t)
		local own = (t - (o.At or 0)) * (o.Speed or 1) + (o.From or 0)
		local at = if where then where(t) else CFrame.identity
		stage:Place(1, at)
		return { At = at, Pose = Moves.sample(pose, own) }
	end)
end

-- Her mother is in this shot.
function Props.mother(stage: Stage): Body?
	local own = stage.Cast[1]
	if not (stage.Close and own) then
		return nil
	end
	local mother = stage.Cast[Props.MOTHER]
	if not mother then
		local model = Costumes.mannequin("Anna")
		model.Name = "Mother"
		stage.SceneMaid:Add(model)
		Costume.mother(model, stage.SceneMaid)
		model.Parent = stage.Folder.Parent or stage.Folder
		local made: Body = Bodies.figure(model, "Anna", stage.SceneMaid)
		stage.Cast[Props.MOTHER] = made
		mother = made
	end
	return mother
end

-- Doubles have nobody who moves their hair. wind: studs per second in the scene's coordinates; or what it is at each time.
function Props.wind(stage: Stage, wind: Vector3 | (t: number) -> Vector3)
	if not stage.Close then
		return
	end
	stage:After(function(t)
		local blows = if type(wind) == "function" then wind(t) else wind
		for _, index in { 1, Props.MOTHER } do
			local body = stage.Cast[index]
			if body then
				Hair.lay(body.Model, stage.Origin:VectorToWorldSpace(blows), t)
			end
		end
	end)
end

function Props.sparks(stage: Stage, middle: Vector3, wind: Vector3, color: Color3?, at: number?)
	Air.motes(stage, middle, Vector3.new(15, 9, 15), {
		Color = color or Look.Moon,
		Glow = true,
		Count = 34,
		Size = 0.09,
		Wind = wind,
		At = at,
	})
end

function Props.eachVictim(stage: Stage, act: (index: number) -> ())
	for index in stage.Cast :: { [number]: Body } do
		if index > 1 and index ~= Props.MOTHER then
			act(index)
		end
	end
end

-- Out of the picture, all of them.
function Props.alone(stage: Stage)
	stage:Each(function()
		Props.eachVictim(stage, function(index)
			stage:Place(index, Props.AWAY)
		end)
	end)
end

-- A model of ours in the scene. Returns the function that puts it somewhere, in the scene's coordinates.
function Props.put(stage: Stage, model: Model): (at: CFrame) -> ()
	model:PivotTo(Pool.Away)
	model.Parent = stage.Folder
	stage.Maid:Add(model)
	return function(at)
		model:PivotTo(stage.Origin * at)
	end
end

-- The ring of a moo in the scene's own time: black and white, and it stands still in an impact.
function Props.moo(stage: Stage, at: number, spot: Vector3, from: number, to: number, high: number, seconds: number)
	local count = 36
	local parts: { BasePart } = {}
	for i = 1, count do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if i % 3 == 0 then Look.Spot elseif i % 9 == 1 then Look.Pink else Look.Milk,
			Material = if i % 3 == 0 then Enum.Material.SmoothPlastic else Enum.Material.Neon,
		})
	end
	stage.Maid:Add(function()
		for _, part in parts do
			Pool.give(part)
		end
	end)
	stage:Each(function(t)
		local u = (t - at) / seconds
		if u < 0 or u >= 1 then
			for _, part in parts do
				part.CFrame = Pool.Away
			end
			return
		end
		local radius = from + (to - from) * Look.out(u)
		local wide = radius * math.pi * 2 / count * 0.82
		for i, part in parts do
			local tall = math.max(0.05, high * math.min(1, (1 - u) * 2) * (0.75 + 0.25 * math.sin(i * 2.4)))
			part.Size = Vector3.new(wide, tall, math.min(0.8, wide * 0.5))
			part.CFrame = stage.Origin
				* CFrame.new(spot)
				* CFrame.Angles(0, i / count * math.pi * 2, 0)
				* CFrame.new(0, tall / 2, -radius)
				* CFrame.Angles(math.rad(-24), 0, 0)
		end
	end)
end

return Props
