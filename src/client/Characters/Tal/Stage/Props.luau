--!strict
-- What several of his scenes need: his pieces, the cape with nobody in it, eyes in the dark, and the colours of the night.

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local Cape = require("../Cape")
local ClientTypes = require("../../../ClientTypes")
local Forest = require("../World/Forest")
local Look = require("../Look")
local Models = require("../Props")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local Props = {}

Props.FACING = CFrame.Angles(0, math.pi, 0)
Props.AWAY = CFrame.new(0, -60, 0)
-- His shots on the map: the lamps have been turned down.
Props.Evening = {
	Brightness = -0.05,
	Contrast = 0.18,
	Saturation = -0.06,
	TintColor = Color3.fromRGB(232, 236, 222),
}

function Props.smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Props.out(t: number): number
	return 1 - (1 - math.clamp(t, 0, 1)) ^ 3
end

function Props.hand(body: Body?, side: string): Vector3?
	local part = body and body.Model:FindFirstChild(side .. "Hand", true) :: BasePart?
	return if part then part.Position else nil
end

function Props.eachVictim(stage: Stage, act: (index: number) -> ())
	for index in stage.Cast :: { [number]: Body } do
		if index > 1 then
			act(index)
		end
	end
end

-- Nobody of the cast is in this picture.
function Props.alone(stage: Stage)
	stage:Each(function()
		for index in stage.Cast :: { [number]: Body } do
			stage:Place(index, Props.AWAY)
		end
	end)
end

function Props.put(stage: Stage, model: Model): Model
	model:PivotTo(stage.Origin * Props.AWAY)
	model.Parent = stage.Folder
	stage.Maid:Add(model)
	return model
end

function Props.piece(stage: Stage, kind: string, tall: number, isHot: boolean?): Model
	return Props.put(stage, Look.piece(kind, tall, isHot))
end

function Props.emptyCape(stage: Stage, isHot: boolean?): Models.Empty
	local cape = Models.emptyCape(isHot)
	cape.Model.Parent = stage.Folder
	stage.Maid:Add(cape.Model)
	return cape
end

--[[
	A double's cape hangs still until somebody moves it. open: how far it stands open, 0 to 1. wind: what blows at it, in the scene, studs a
	second. Called for every shot he is in.
]]
function Props.cape(stage: Stage, open: ((t: number) -> number)?, wind: ((t: number) -> Vector3)?)
	local body = stage.Cast[1]
	if not (body and stage.Close) then
		return
	end
	stage:After(function(t)
		local blows = if wind then stage.Origin:VectorToWorldSpace(wind(t)) else Vector3.zero
		Cape.lay(body.Model, blows, t, if open then open(t) else 0)
	end)
end

-- A shining part that waits outside the picture until it is put somewhere.
function Props.glow(stage: Stage, kind: Build.Shape, color: Color3): BasePart
	local part = Build.part(kind, Vector3.one * 0.05, stage.Origin * Props.AWAY, color, {
		Material = Enum.Material.Neon,
		Anchored = true,
		Shadow = false,
	})
	part.Parent = stage.Folder
	stage.Maid:Add(part)
	return part
end

export type Pair = { At: Vector3, Size: number, From: number }

-- Eyes that open one pair after the other. They look to where the lens is.
function Props.eyes(stage: Stage, list: { Pair }, to: number?)
	for _, pair in list do
		local parts = { Props.glow(stage, "Block", Look.Ember), Props.glow(stage, "Block", Look.Ember) }
		stage:After(function(t, lens)
			local open = Props.out((t - pair.From) / 0.12)
			local since = t - pair.From
			if since > 0.5 and since < 0.6 then
				open = 0.1 -- a blink
			end
			if to and t > to then
				open = 0
			end
			local at = stage.Origin * pair.At
			local face = CFrame.lookAt(at, lens.Position)
			for i, part in parts do
				if open <= 0 then
					part.CFrame = stage.Origin * Props.AWAY
				else
					local side = i * 2 - 3
					part.Size = Vector3.new(pair.Size * 1.4, math.max(0.03, pair.Size * open), 0.05)
					part.CFrame = face
						* CFrame.new(side * pair.Size * 1.25, 0, 0)
						* CFrame.Angles(0, 0, math.rad(-10 * side))
				end
			end
		end)
	end
end

-- The wood they are in, once they are in it: how far the trees have come up, and how many eyes are open.
function Props.forest(stage: Stage, up: (t: number) -> number, eyes: ((t: number) -> number)?)
	local forest: Forest.Forest? = nil
	stage:Each(function(t)
		forest = forest or Forest.near(stage.Origin.Position)
		if forest then
			Forest.rise(forest, up(t))
			forest.Eyes = if eyes then eyes(t) else 1
		end
	end)
	stage.Maid:Add(function()
		if forest then
			Forest.rise(forest, 1)
			forest.Eyes = 1
		end
	end)
end

function Props.embers(stage: Stage, middle: Vector3, wind: Vector3, at: number?, count: number?)
	Air.motes(stage, middle, Vector3.new(12, 8, 12), {
		Color = Look.Ember,
		Glow = true,
		Count = count or 24,
		Size = 0.12,
		Wind = wind,
		At = at,
	})
end

return Props
