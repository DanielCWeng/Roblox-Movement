--!strict
-- What several of his shots use: easing, his microphone, holding the show still.

local Build = require("../../../Model/Build")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../../ClientTypes")
local Glitter = require("../Glitter")
local Pieces = require("../../../Model/Pieces")
local Show = require("../World/Show")

type Stage = ClientTypes.Stage

local SELF = Characters.get("Niemann")

local Props = {}

-- The colours of his shots on the map: the evening of a show.
Props.Dusk = {
	Brightness = -0.06,
	Contrast = 0.12,
	Saturation = -0.06,
	TintColor = Color3.fromRGB(232, 212, 244),
}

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

-- A microphone on a stand; from `pushed` on (seconds) it falls over. foot: in scene coordinates.
function Props.micStand(stage: Stage, foot: CFrame, pushed: number)
	local stand = Build.model("MicStand", {
		Build.part(
			"Cylinder",
			Vector3.new(3.7, 0.12, 0.12),
			CFrame.new(0, 1.85, 0) * Build.turn(0, 0, 90),
			Glitter.Gold,
			{ Material = Enum.Material.Metal }
		),
		Build.part(
			"Cylinder",
			Vector3.new(0.16, 1.5, 1.5),
			CFrame.new(0, 0.08, 0) * Build.turn(0, 0, 90),
			Glitter.Night
		),
	})
	stand.Parent = stage.Folder
	stage.Maid:Add(stand)
	local mic = Props.microphone(stage.Folder, stage.Maid, 1.1)
	stage:Each(function(t)
		local fall = Props.part(t, pushed, pushed + 0.3) ^ 2
		local at = stage.Origin * foot * Build.turn(-88 * fall, 12 * fall, 0)
		stand:PivotTo(at)
		mic:PivotTo(at * CFrame.new(0, 3.9, 0.15) * Build.turn(34, 0, 0))
	end)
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
