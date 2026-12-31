--!strict
-- What several of his scenes need: lines and boxes at a time of the shot, ghosts, his furniture, and the colours.

local Air = require("../../../Scenes/Air")
local Arms = require("../World/Arms")
local ClientTypes = require("../../../ClientTypes")
local Look = require("../Look")
local Pieces = require("../../../Model/Pieces")
local Seat = require("../Seat")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local Props = {}

Props.FACING = CFrame.Angles(0, math.pi, 0)
Props.AWAY = CFrame.new(0, -60, 0)
-- His shots on the map: the light late in the day, and the blue a little deeper than it is.
Props.Dusk = {
	Brightness = -0.03,
	Contrast = 0.16,
	Saturation = 0.04,
	TintColor = Color3.fromRGB(250, 230, 210),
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

-- A woven line between two spots of the scene, drawn from `at` on in `seconds`; it stays until `to`.
function Props.line(
	stage: Stage,
	from: Vector3,
	goal: Vector3,
	wide: number,
	at: number,
	seconds: number,
	to: number?,
	color: Color3?
)
	local ribbon = Look.ribbon(color)
	stage.Maid:Add(ribbon.Give)
	local ends = to or math.huge
	stage:Each(function(t)
		local head = Props.out((t - at) / seconds)
		local tail = math.clamp((t - ends) / 0.12, 0, 1)
		if t < at or tail >= 1 then
			ribbon.Place(stage.Origin.Position, stage.Origin.Position, 0)
			return
		end
		ribbon.Place(stage.Origin * from:Lerp(goal, tail), stage.Origin * from:Lerp(goal, head), wide)
	end)
end

-- Somebody of the cast as a ghost. where(t): their feet in the scene and how much one sees through, or nil for not there.
function Props.ghost(stage: Stage, index: number, color: Color3, where: (t: number) -> (CFrame?, number?))
	local body = stage.Cast[index]
	if not body then
		return
	end
	-- Taken when it is first shown, so that it has the pose of that moment.
	local draw: ((CFrame, number) -> ())?, give: (() -> ())? = nil, nil
	stage.Maid:Add(function()
		if give then
			give()
		end
	end)
	stage:After(function(t)
		local at, clear = where(t)
		if at and not draw then
			draw, give = Look.ghost(body, color)
		end
		if draw then
			draw(if at then stage.Origin * at * CFrame.new(0, 3, 0) else CFrame.new(0, -900, 0), clear or 0.5)
		end
	end)
end

function Props.sparks(stage: Stage, middle: Vector3, wind: Vector3, color: Color3?, at: number?)
	Air.motes(stage, middle, Vector3.new(13, 9, 13), {
		Color = color or Look.Gold,
		Glow = true,
		Count = 26,
		Size = 0.09,
		Wind = wind,
		At = at,
	})
end

function Props.eachVictim(stage: Stage, act: (index: number) -> ())
	for index in stage.Cast :: { [number]: Body } do
		if index > 1 then
			act(index)
		end
	end
end

local function put(stage: Stage, model: Model): Model
	model.Parent = stage.Folder
	stage.Maid:Add(model)
	return model
end

function Props.piece(stage: Stage, kind: string, tall: number, color: Color3?): Model
	return put(stage, Pieces.piece(kind, tall, { Color = color or Look.Paper, Trim = Look.Gold, Detail = 0.6 }))
end

function Props.chair(stage: Stage, light: boolean): Model
	local model = put(stage, Seat.chair(light))
	model:PivotTo(stage.Origin)
	return model
end

function Props.table(stage: Stage, light: boolean): Model
	local model = put(stage, Seat.table(light))
	model:PivotTo(stage.Origin)
	return model
end

-- One of the four arms stands `up(t)` studs over its place, or over `where` on the board. Only in his domain.
function Props.arm(stage: Stage, name: string, up: (t: number) -> number, where: CFrame?)
	local arms = Arms.near(stage.Origin.Position)
	if not arms then
		return
	end
	stage:Each(function(t)
		Arms.lift(arms, name, up(t), where)
	end)
	stage.Maid:Add(function()
		Arms.lift(arms, name, 0)
	end)
end

return Props
