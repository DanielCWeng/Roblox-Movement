--!strict
-- What several of his shots use: easing, his own close-up hands, the chair, shadows that are longer than what throws them.

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local Camera = require("../../../View/Camera")
local Chair = require("../Chair")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local HeroHand = require("../../../Model/HeroHand")
local Marble = require("../Marble")
local Pool = require("../../../Fx/Pool")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local SLEEVE, SKIN = Color3.fromRGB(38, 40, 48), Color3.fromRGB(236, 198, 170)
local SHADE = Color3.fromRGB(44, 41, 39)
local LENS = 3.6 -- studs: closer than this a body is in the way of the camera
local CUT_FROM = 100 -- degrees: a camera that has to turn this far home doesn't fly, it cuts

local Props = {}

function Props.smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Props.out(t: number): number
	return 1 - (1 - math.clamp(t, 0, 1)) ^ 3
end

-- The floor under him. On his own screen that is where the shot puts him; for everybody else, where he really stands.
function Props.feet(stage: Stage, own: CFrame?): CFrame
	local body = stage.Cast[1]
	return if stage.Close or not body then stage.Origin * (own or CFrame.identity) else Marble.stand(body)
end

function Props.everyVictim(stage: Stage, draw: (index: number, body: Body) -> ())
	for index, body in stage.Cast :: { [number]: Body } do
		if index > 1 then
			draw(index, body)
		end
	end
end

-- Everybody sees themselves alone, in the place of the first of them; the others are nowhere for as long as the shot.
function Props.filmed(stage: Stage): (number, Body?)
	local index = 2
	Props.everyVictim(stage, function(i, body)
		if stage.Viewer == "Victim" and body.IsLocal then
			index = i
		end
	end)
	stage:Each(function()
		Props.everyVictim(stage, function(i)
			if i ~= index then
				stage:Place(i, CFrame.new(0, -90, 0))
			end
		end)
	end)
	return index, stage.Cast[index]
end

-- The camera flies home to behind somebody's back, and that way may lead through their head: until it has passed, they are
-- not there.
local function keepOffTheLens(stage: Stage)
	local gone: { [Body]: boolean } = {}
	stage:Each(function()
		local eye = workspace.CurrentCamera.CFrame.Position
		for _, double in stage.Cast :: { [number]: Body } do
			local body = Bodies.get(double.Id)
			if not body then
				continue
			end
			local away = eye - body.Root.Position
			local inTheWay = Vector3.new(away.X, math.max(0, math.abs(away.Y) - 2), away.Z).Magnitude < LENS
			if inTheWay and not gone[body] then
				gone[body] = true
				Doubles.hide(body)
			elseif gone[body] and not inTheWay then
				gone[body] = nil
				Doubles.unhide(body)
			end
		end
	end)
	stage.Maid:Add(function()
		for body in gone do
			Doubles.unhide(body)
		end
	end)
end

-- Home is behind one's own back again, looking where one looked before; in the arena, at the other one. The camera's blend
-- forgets that direction as soon as it begins, so it is said again in every frame.
local function goHome(stage: Stage, inArena: boolean?)
	local before = Camera.own().LookVector
	local decided = false
	stage:Each(function()
		if Camera.isTaken() then
			return
		end
		local mine = Bodies.mine()
		local home = if inArena and mine then mine.Root.CFrame.LookVector else before
		if not decided then
			decided = true
			local from = Marble.flat(workspace.CurrentCamera.CFrame.LookVector)
			if math.deg(from:Angle(Marble.flat(home))) > CUT_FROM then
				Camera.take("Magnus")
				Camera.give("Magnus", 0)
			end
		end
		Camera.turn(home)
	end)
end

-- The real people are back, on the same spots: the doubles have to go, or everybody is there twice.
function Props.leave(stage: Stage, inArena: boolean?)
	stage:Pose(1, "Idle")
	stage:Each(function()
		for index in stage.Cast :: { [number]: Body } do
			stage:Place(index, CFrame.new(0, -90, 0))
		end
	end)
	if stage.Close then
		keepOffTheLens(stage)
		goHome(stage, inArena)
	end
end

function Props.pose(stage: Stage, pose: string, options: ClientTypes.PoseOptions?)
	Props.everyVictim(stage, function(index)
		stage:Pose(index, pose, options)
	end)
end

function Props.put(stage: Stage, model: Model, keep: boolean?): Model
	model:PivotTo(Pool.Away)
	model.Parent = stage.Folder
	local maid = if keep then stage.SceneMaid else stage.Maid
	maid:Add(model)
	return model
end

-- A turn whose z points along `z` and whose y is as near to `up` as it can be.
function Props.aim(z: Vector3, up: Vector3): CFrame
	z = z.Unit
	local x = up:Cross(z).Unit
	return CFrame.fromMatrix(Vector3.zero, x, z:Cross(x), z)
end

function Props.hand(stage: Stage, scale: number, left: boolean?): HeroHand.Hand
	local own = stage.Cast[1]
	local part = own and own.Model:FindFirstChild("RightHand") :: BasePart?
	local hand = HeroHand.new(if part then part.Color else SKIN, SLEEVE, left)
	hand.Model:ScaleTo(scale)
	hand.Model.Parent = stage.Folder
	stage.Maid:Add(hand.Model)
	return hand
end

-- The one chair of a scene. It is simply there, and later it is not.
function Props.chair(stage: Stage, feet: CFrame)
	local chair: Model = stage.Memory.Chair or Chair.new(stage.Folder)
	if not stage.Memory.Chair then
		stage.Memory.Chair = chair
		stage.SceneMaid:Add(chair)
	end
	chair:PivotTo(Chair.at(feet))
end

function Props.noChair(stage: Stage)
	local chair = stage.Memory.Chair :: Model?
	if chair then
		stage.Memory.Chair = nil
		chair:Destroy()
	end
end

-- Dark shapes that lie on the floor. rows: { x, z, wide, long, turn? }; without `long` it is a disc.
function Props.shadow(stage: Stage, rows: { { number } }): Model
	local parts = {}
	for i, row in rows do
		-- No two at one height, or they flicker where they overlap.
		local at = CFrame.new(row[1], i * 0.004, row[2]) * CFrame.Angles(0, math.rad(row[5] or 0), 0)
		local look = { Anchored = true, Shadow = false }
		table.insert(
			parts,
			if row[4]
				then Build.part("Block", Vector3.new(row[3], 0.04, row[4]), at, SHADE, look)
				else Build.part(
					"Cylinder",
					Vector3.new(0.04, row[3], row[3]),
					at * CFrame.Angles(0, 0, math.pi / 2),
					SHADE,
					look
				)
		)
	end
	return Props.put(stage, Build.model("Shadow", parts))
end

return Props
