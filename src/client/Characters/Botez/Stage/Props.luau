--!strict
--[[
	What several of their scenes need. First of all the other sister: she isn't in the cast the server sends, so she joins it here
	under a number of her own, and from then on she can be posed, placed, struck and lit like everybody else.
]]

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Locks = require("../Locks")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Sister = require("../Sister")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local Props = {}

Props.HERS = 9 -- the other sister's place in the cast
Props.BESIDE = 2.6 -- studs between the two
Props.FACING = CFrame.Angles(0, math.pi, 0)
Props.AWAY = CFrame.new(0, -60, 0)
-- Their shots on the map: an early evening, so that pink stays pink and teal stays teal.
Props.Evening = { Brightness = -0.02, Contrast = 0.16, Saturation = 0.08, TintColor = Color3.fromRGB(252, 234, 240) }

-- The other sister is in this shot. Only for whoever is in the scene: from outside one sees the two real ones.
function Props.join(stage: Stage): Body?
	local own = stage.Cast[1]
	if not (stage.Close and own) then
		return nil
	end
	local sister = stage.Cast[Props.HERS]
	if not sister then
		sister = Sister.new(own.Model, stage.Folder, stage.SceneMaid)
		stage.Cast[Props.HERS] = sister
	end
	return sister
end

-- Which of the two in the cast is the little one; her colour is pink, whoever is steered.
function Props.colorOf(stage: Stage, index: number): Color3
	local body = stage.Cast[index]
	return if body then Look.Of[Sister.styleOf(body.Model)] else Look.Pink
end

function Props.bothPose(stage: Stage, pose: string, options: ClientTypes.PoseOptions?)
	stage:Pose(1, pose, options)
	local mirrored: any = if options then table.clone(options) else {}
	mirrored.Mirror = not mirrored.Mirror
	stage:Pose(Props.HERS, pose, mirrored)
end

-- Side by side from here on, both looking along -z of `at`.
function Props.sideBySide(stage: Stage, at: CFrame?, apart: number?)
	local middle = at or CFrame.identity
	stage:Each(function()
		stage:Place(Props.HERS, middle * CFrame.new(apart or Props.BESIDE, 0, 0))
	end)
end

-- A rim in the other one's colour for each, so that one sees whose light falls on whom.
function Props.rims(stage: Stage, width: number?)
	stage:Rim(1, Props.colorOf(stage, Props.HERS), { Side = 1, Width = width })
	stage:Rim(Props.HERS, Props.colorOf(stage, 1), { Side = -1, Width = width })
end

--[[
	Doubles have nobody who moves their hair. wind: studs per second in the scene's coordinates; or what it is at each time.
]]
function Props.wind(stage: Stage, wind: Vector3 | (t: number) -> Vector3)
	if not stage.Close then
		return
	end
	stage:After(function(t)
		local blows = if type(wind) == "function" then wind(t) else wind
		for _, index in { 1, Props.HERS } do
			local body = stage.Cast[index]
			if body then
				Locks.lay(body.Model, stage.Origin:VectorToWorldSpace(blows), t)
			end
		end
	end)
end

function Props.awake(stage: Stage, on: boolean)
	for _, index in { 1, Props.HERS } do
		local body = stage.Cast[index]
		if stage.Close and body then
			if on then
				Costume.Awaken(body)
			else
				Costume.Calm(body)
			end
		end
	end
end

function Props.hand(body: Body?, side: string): Vector3?
	local part = body and body.Model:FindFirstChild(side .. "Hand", true) :: BasePart?
	return if part then part.Position else nil
end

function Props.sparks(stage: Stage, middle: Vector3, wind: Vector3, color: Color3?, at: number?)
	Air.motes(stage, middle, Vector3.new(13, 9, 13), {
		Color = color or Look.Paper,
		Glow = true,
		Count = 30,
		Size = 0.09,
		Wind = wind,
		At = at,
	})
end

function Props.eachVictim(stage: Stage, act: (index: number) -> ())
	for index in stage.Cast :: { [number]: Body } do
		if index > 1 and index ~= Props.HERS then
			act(index)
		end
	end
end

--[[
	A ring of their bars at a moment of the shot, in the scene's coordinates and in its time: it stands still in an impact.
	from, to: radius. high: of a bar.
]]
function Props.ring(
	stage: Stage,
	at: number,
	spot: Vector3,
	from: number,
	to: number,
	high: number,
	seconds: number,
	color: Color3?
)
	local parts: { BasePart } = {}
	local count = 30
	for i = 1, count do
		parts[i] = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = color or (if i % 2 == 0 then Look.Pink else Look.Teal),
			Material = Enum.Material.Neon,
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
		local wide = math.clamp(radius * math.pi * 2 / count * 0.5, 0.1, 1.4)
		for i, part in parts do
			local tall = math.max(0.05, high * math.min(1, (1 - u) * 1.8) * Look.level(i, t))
			part.Size = Vector3.new(wide, tall, math.min(0.4, wide * 0.6))
			part.CFrame = stage.Origin
				* CFrame.new(spot)
				* CFrame.Angles(0, i / count * math.pi * 2, 0)
				* CFrame.new(0, tall / 2, -radius)
		end
	end)
end

-- She was somewhere else a moment ago: bars as high as she is, where she stands now.
function Props.column(stage: Stage, at: number, spot: Vector3, color: Color3)
	Props.ring(stage, at, spot, 0.9, 1.5, 5.6, 0.26, color)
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

return Props
