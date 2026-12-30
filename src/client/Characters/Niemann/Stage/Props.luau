--!strict
-- What several of his shots use: easing, his microphone, holding the show still.

local Bodies = require("../../../Bodies")
local Camera = require("../../../View/Camera")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Glitter = require("../Glitter")
local Pieces = require("../../../Model/Pieces")
local Show = require("../World/Show")

type Stage = ClientTypes.Stage

local SELF = Characters.get("Niemann")
local REJOIN = { From = Vector3.new(1.8, 1, -8), Behind = Vector3.new(0, 4, 13), At = Vector3.new(0, 1.2, 0) } -- seen from his body

local Props = {}

function Props.smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Comes in fast and goes a little too far.
function Props.over(t: number): number
	t = math.clamp(t, 0, 1) - 1
	return 1 + 2.7 * t * t * t + 1.7 * t * t
end

-- How far through `from` to `to` (seconds) this moment is.
function Props.part(t: number, from: number, to: number): number
	return math.clamp((t - from) / (to - from), 0, 1)
end

function Props.everyVictim(stage: Stage, pose: string, options: ClientTypes.PoseOptions?)
	for index in stage.Cast :: { [number]: any } do
		if index > 1 then
			stage:Pose(index, pose, options)
		end
	end
end

-- Where somebody's feet are, in scene coordinates: in the scene itself where the shot has put them, else wherever they stand.
function Props.feet(stage: Stage, index: number, inShot: CFrame): CFrame
	local body = stage.Cast[index]
	return if stage.Close or not body
		then inShot
		else stage.Origin:ToObjectSpace(body.Root.CFrame * CFrame.new(0, -3, 0))
end

--[[
	Before the camera is given back at the end of a shot that played somewhere else (a set, or the room of a domain that is gone).
	Without this it would fly from there to the player, over the whole sky. He is seen from the front once more; everybody else is
	simply back in their own view.
]]
function Props.rejoin(stage: Stage)
	if not stage.Close then
		return
	end
	-- The figures of the scene would stand in the middle of the real ones from here on.
	for _, double in stage.Cast :: { [number]: ClientTypes.Body } do
		double.Model.Parent = nil
	end
	local mine, own = Bodies.mine(), stage.Cast[1]
	if mine and own and mine.Id == own.Id then
		local root = mine.Root.CFrame
		workspace.CurrentCamera.CFrame = CFrame.lookAt(root * REJOIN.From, root * REJOIN.At)
	else
		if mine then -- the set is gone already, and their own camera only looks from the next picture on
			local root = mine.Root.CFrame
			workspace.CurrentCamera.CFrame = CFrame.lookAt(root * REJOIN.Behind, root * REJOIN.At)
		end
		Camera.give("Scene", 0)
	end
end

-- One of his poses on somebody else. A pose is looked up by the character of the double, so for this shot it is one of him.
-- Whoever only watches sees the real body, which nobody may touch: that one gets a pose everybody has.
function Props.lend(stage: Stage, index: number, pose: string, plain: string, options: ClientTypes.PoseOptions?)
	local body = stage.Cast[index]
	if body and stage.Close then
		local own = body.Character
		if own.Id ~= SELF.Id then
			body.Character = SELF
			stage.Maid:Add(function()
				body.Character = own
			end)
		end
		stage:Pose(index, pose, options)
	else
		stage:Pose(index, plain, options)
	end
end

function Props.microphone(folder: Instance, maid: ClientTypes.Maid, size: number): Model
	local mic = Pieces.prop("Microphone", size, { Color = Glitter.Night, Trim = Glitter.Gold })
	mic.Parent = folder
	maid:Add(mic)
	return mic
end

-- The show round this scene, held still for as long as the scene lasts; nil on a client that isn't in there.
function Props.show(stage: Stage): Show.Show?
	local memory = stage.Memory
	if memory.Show == nil then
		local show = Show.at(stage.Origin.Position)
		memory.Show = show or false
		if show then
			Show.hold(show)
			stage.SceneMaid:Add(function()
				Show.release(show)
			end)
		end
	end
	return memory.Show or nil
end

return Props
