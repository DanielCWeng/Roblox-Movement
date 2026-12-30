--!strict
-- Things his scenes share: the white knight on its own, squares that forget to fall, light that hangs from the sky.

local Animator = require("../../../Anim/Animator")
local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local Camera = require("../../../View/Camera")
local ClientTypes = require("../../../ClientTypes")
local Doubles = require("../../../Scenes/Doubles")
local Paint = require("../Paint")
local Pieces = require("../../../Model/Pieces")

type Stage = ClientTypes.Stage

local LENS_CLEAR = 7 -- studs
local EYES, THROUGH = Vector3.new(0, 1.2, 0), 3.4 -- the way back from a shot of his face leads through his head

local Props = {}

-- The one he carries, for close-ups: ivory, green mane, every part of it there.
function Props.knight(stage: Stage, height: number): Model
	local model = Pieces.piece("Knight", height, { Color = Paint.Bone, Trim = Paint.Leaf })
	model.Parent = stage.Folder
	stage.Maid:Add(model)
	return model
end

function Props.eachVictim(stage: Stage, act: (index: number, body: ClientTypes.Body) -> ())
	for index, body in stage.Cast :: { [number]: ClientTypes.Body } do
		if index > 1 then
			act(index, body)
		end
	end
end

function Props.victims(stage: Stage, pose: string, options: ClientTypes.PoseOptions?)
	Props.eachVictim(stage, function(index)
		stage:Pose(index, pose, options)
	end)
end

-- One bit of grass, dust or paper; every fourth one has caught some of the light.
function Props.scrap(stage: Stage, i: number): BasePart
	local part = Build.part(
		if i % 3 == 0 then "Wedge" else "Block",
		Vector3.new(0.1, 0.3, 0.3) * (0.4 + i * 0.37 % 0.8),
		CFrame.identity,
		if i % 4 == 0 then Paint.Green else Color3.fromRGB(196, 214, 190),
		{ Anchored = true, Shadow = false, Material = if i % 4 == 0 then Enum.Material.Neon else nil }
	)
	part.Parent = stage.Folder
	stage.Maid:Add(part)
	return part
end

--[[
	Bits of grass and dust that leave the ground round a place and go up. half: how far sideways; speed: studs per second.
	A picture of any moment can be drawn on its own.
]]
function Props.floats(stage: Stage, middle: Vector3, half: number, count: number, speed: number, from: number?)
	local random = Random.new(count)
	local list = {}
	for i = 1, count do
		list[i] = {
			Part = Props.scrap(stage, i),
			At = middle + Vector3.new(random:NextNumber(-half, half), 0, random:NextNumber(-half, half)),
			Wait = random:NextNumber(0, 0.5) + (from or 0),
			Speed = speed * random:NextNumber(0.6, 1.4),
			Spin = random:NextNumber(-3, 3),
		}
	end
	stage:Each(function(t)
		for _, one in list do
			local now = math.max(0, t - one.Wait)
			one.Part.CFrame = stage.Origin
				* CFrame.new(one.At + Vector3.new(0, 0.1 + one.Speed * now * math.min(1, now * 1.6), 0))
				* CFrame.Angles(one.Spin * now, one.Spin * 3, one.Spin * now * 0.6)
			one.Part.Transparency = if now <= 0 then 1 else 0
		end
	end)
end

-- A line of light from a point to far above it.
function Props.thread(stage: Stage): (from: Vector3, long: number, wide: number) -> ()
	local part = Build.part("Block", Vector3.one * 0.05, CFrame.identity, Paint.Green, {
		Anchored = true,
		Shadow = false,
		Material = Enum.Material.Neon,
	})
	part.Parent = stage.Folder
	stage.Maid:Add(part)
	return function(from, long, wide)
		part.Size = Vector3.new(wide, math.max(0.05, long), wide)
		part.CFrame = CFrame.new(from + Vector3.new(0, long / 2, 0))
		part.Transparency = if long < 0.1 then 1 else 0
	end
end

-- Somebody who happens to stand where the camera has to be isn't in this picture.
function Props.clearsLens(stage: Stage)
	if not stage.Close then
		return
	end
	local gone: { ClientTypes.Body } = {}
	stage.Maid:Add(function()
		for _, body in gone do
			Doubles.unhide(body)
		end
	end)
	stage:Each(function(t)
		local lens = stage:Lens(t).Position
		for _, body in Bodies.all() do
			if (body.Root.Position - lens).Magnitude < LENS_CLEAR and not Doubles.isCovered(body) then
				Doubles.hide(body)
				table.insert(gone, body)
			end
		end
	end)
end

-- Small shakes for as long as something heavy moves. Returns what ends them.
function Props.trembles(stage: Stage, seconds: number): () -> ()
	local thread = task.spawn(function()
		for _ = 1, math.floor(stage.Seconds / 0.12) do
			Camera.shake("Light")
			task.wait(0.12)
		end
	end)
	local stops = task.delay(seconds + stage.Seconds, task.cancel, thread)
	return function()
		pcall(task.cancel, thread)
		pcall(task.cancel, stops)
	end
end

-- Which way the player was looking before the scene took the camera.
function Props.remember(stage: Stage)
	stage.Memory.Look = stage.Memory.Look or Camera.look()
end

--[[
	For the shot in which the player gets the camera back: they look the way they looked before, or along their fighter after
	a change of place. Said every frame, because while the view is eased back Roblox takes its direction from the easing.
	The figures are gone by then, so the pose goes to the fighter himself.
]]
function Props.handsBack(stage: Stage, pose: string?, from: number?)
	local caster = stage.Cast[1]
	local real = caster and Bodies.get(caster.Id)
	if real and pose then
		Animator.play(real, pose, "Scene", { FadeSeconds = 0, From = from, Hold = true })
		stage.Maid:Add(function()
			Animator.stop(real, "Scene", 0.2)
		end)
	end
	local mine = Bodies.mine()
	if not stage.Close or not mine then
		return
	end
	local look = stage.Memory.Look or mine.Root.CFrame.LookVector
	stage.Maid:Add(function()
		Doubles.unhide(mine)
	end)
	stage:Each(function()
		Camera.turn(look)
		local lens = workspace.CurrentCamera.CFrame.Position
		if (mine.Root.Position + EYES - lens).Magnitude < THROUGH then
			Doubles.hide(mine)
		else
			Doubles.unhide(mine)
		end
	end)
end

return Props
