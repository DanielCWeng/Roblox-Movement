--!strict
-- What several of his shots use: easing, his own close-up hands, the chair, shadows that are longer than what throws them.

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local Chair = require("../Chair")
local ClientTypes = require("../../../ClientTypes")
local HeroHand = require("../../../Model/HeroHand")
local Marble = require("../Marble")
local Pool = require("../../../Fx/Pool")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local SLEEVE, SKIN = Color3.fromRGB(38, 40, 48), Color3.fromRGB(236, 198, 170)
local IVORY = Color3.fromRGB(238, 230, 212)
local SHADE = Color3.fromRGB(44, 41, 39)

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

-- How his cuts look: colours almost gone, dust that hardly moves.
function Props.dim(stage: Stage, middle: Vector3)
	stage:Grade({ Saturation = -0.6, Contrast = 0.22, Brightness = -0.06 })
	Air.motes(
		stage,
		middle,
		Vector3.new(12, 8, 12),
		{ Wind = Vector3.new(0.3, 0.2, 0.1), Count = 34, Color = IVORY, Size = 0.09 }
	)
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
