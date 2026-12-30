--!strict
--[[
	SceneStage: what the stage function of a shot gets to work with (ClientTypes.Stage).
	One is made for each shot. It draws nothing itself: `step` puts figures, poses and everything registered with Each where
	they belong at a time of the shot.
]]

local Animator = require("../Anim/Animator")
local Bodies = require("../Bodies")
local Characters = require("../Characters")
local ClientTypes = require("../ClientTypes")
local Doubles = require("./Doubles")
local Light = require("./Light")
local SharedSets = require("./SharedSets")
local ShotTools = require("./ShotTools")
local ShotList = require("@game/ReplicatedStorage/Shared/Core/ShotList")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Sounds = require("../Sound/Sounds")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Body = ClientTypes.Body
type Stage = ClientTypes.Stage

-- The parts of a playing scene that a shot needs. ScenePlayer has more.
export type Scene = {
	Owner: string,
	Cast: { Body? },
	Folder: Folder,
	Maid: ClientTypes.Maid,
	Memory: { [string]: any },
	Short: boolean,
	Viewer: string,
	Close: boolean,
	Origin: () -> CFrame, -- depends on the moment: the map, or the inside of a domain
}

export type Running = {
	Stage: Stage,
	Entry: ShotList.Entry,
	Maid: ClientTypes.Maid,
	Draws: { (number) -> () },
	Beats: { [number]: { Doubles.Beat } },
	Faces: { [number]: { { At: number, Face: string } } },
	Placed: { [number]: CFrame },
	Set: CFrame?, -- the shot plays in a set of its own, here
	LensAt: (number) -> CFrame,
	Tools: ShotTools.Tools,
	Waiting: { { At: number, Act: () -> () } }?, -- sounds and poses of real bodies, until the first step has started them
	Passed: number, -- how much of the shot was over when it began here
}

-- Far from the map and from every domain; only this client has anything there.
local PRIVATE = CFrame.new(0, 2600, 2400)
local VOID = 320 -- studs from wall to wall
local ARC = math.rad(Config.Fight.Domain.ArcDegrees)
local MARK = Config.Fight.Domain.MarkDistance
local STILL: Doubles.Beat = { Pose = "Idle", At = 0, Speed = 1, Fade = 0, Mirror = false, From = 0 }

local SWELL_BEATS, SWELL_RUSH = 9, 1.7
local TAIL_AFTER = 0.05 -- seconds: what still rolls when the blow is over

local SceneStage = {}

-- Where somebody stands if the shot says nothing: the first in the middle, the others opposite on a circle.
local function turnTo(index: number): CFrame
	local step = math.ceil((index - 2) / 2) * (if index % 2 == 1 then 1 else -1)
	return CFrame.Angles(0, step * ARC, 0)
end

local function mark(index: number): CFrame
	if index == 1 then
		return CFrame.identity
	end
	return turnTo(index) * CFrame.new(0, 0, -MARK) * CFrame.Angles(0, math.pi, 0)
end

-- For a camera that is set up for the first victim: turned round the first of the cast, it films the one with this number.
function SceneStage.turnTo(index: number): CFrame
	return if index > 2 then turnTo(index) else CFrame.identity
end

local function void(folder: Folder, origin: CFrame)
	for _, axis in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
		for _, side in { -1, 1 } do
			local wall = Instance.new("Part")
			wall.Anchored, wall.CanCollide, wall.CanQuery, wall.CanTouch = true, false, false, false
			wall.CastShadow = false
			wall.Color = Color3.new(0, 0, 0)
			wall.Material = Enum.Material.SmoothPlastic
			wall.Reflectance = 0
			wall.Size = Vector3.one * VOID - axis * (VOID - 2)
			wall.CFrame = origin + axis * side * VOID / 2
			wall.Parent = folder
		end
	end
end

local VOID_LIGHT = {
	Ambient = Color3.fromRGB(58, 56, 66),
	OutdoorAmbient = Color3.fromRGB(58, 56, 66),
	Brightness = 0.6,
	EnvironmentDiffuseScale = 0,
	EnvironmentSpecularScale = 0,
	Atmosphere = false,
}

local function openSet(running: Running, owner: string, name: string)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = running.Stage.Folder
	running.Maid:Add(folder)
	running.Set = PRIVATE
	running.Stage.Origin = PRIVATE
	if name == "Void" then
		void(folder, PRIVATE)
		Light.push("Set", VOID_LIGHT)
	else
		local world: ClientTypes.World? = Characters.part(owner, "World")
		local sets: { [string]: any }? = if owner == "Shared" then SharedSets else world and world.Sets
		local set: any = sets and sets[name]
		assert(set, `{owner} has no set called {name}`)
		set.Build(folder, PRIVATE, running.Maid)
		Light.push("Set", set.Lighting)
	end
	running.Maid:Add(function()
		Light.pop("Set")
	end)
end

function SceneStage.begin(scene: Scene, entry: ShotList.Entry, lensAt: (number) -> CFrame, passed: number): Running
	local maid = Trove.new() :: any
	local running: Running
	local waiting: { { At: number, Act: () -> () } } = {}
	local stage: Stage
	stage = {
		Cast = scene.Cast,
		Origin = scene.Origin(),
		Folder = scene.Folder,
		Seconds = entry.Seconds,
		Short = scene.Short,
		Viewer = scene.Viewer :: any,
		Close = scene.Close,
		Maid = maid,
		SceneMaid = scene.Maid,
		Memory = scene.Memory,
		Each = function(_, draw)
			table.insert(running.Draws, draw)
		end,
		Pose = function(_, index, pose, options)
			local body = scene.Cast[index]
			local o: ClientTypes.PoseOptions = options or {}
			local home = scene.Close and entry.Shot.From == nil
			if home and body then
				body = Bodies.get(body.Id)
			end
			if not body then
				return
			elseif home or not scene.Close then
				-- A real body, seen from outside or just given back: played like any other animation.
				table.insert(waiting, {
					At = o.At or 0,
					Act = function()
						Animator.play(body, pose, "Scene", { Speed = o.Speed, Mirror = o.Mirror, Hold = true })
					end,
				})
				return
			end
			local beats = running.Beats[index] or {}
			running.Beats[index] = beats
			table.insert(beats, {
				Pose = pose,
				At = o.At or 0,
				Speed = o.Speed or 1,
				Fade = o.Fade or 0.12,
				Mirror = o.Mirror == true,
				From = o.From or 0,
			})
		end,
		Face = function(_, index, face, at)
			local faces = running.Faces[index] or {}
			running.Faces[index] = faces
			table.insert(faces, { At = at or 0, Face = face })
		end,
		Place = function(_, index, feet)
			running.Placed[index] = feet
		end,
		Lens = function(_, t)
			return lensAt(t)
		end,
		World = function(_, name)
			if name and scene.Close and not running.Set then
				openSet(running, scene.Owner, name)
			end
		end,
		Sound = function(_, name, at)
			if (at or 0) < passed - 0.1 then
				return
			end
			table.insert(waiting, {
				At = at or 0,
				Act = function()
					Sounds.play(name, if scene.Close then nil else (scene.Origin() :: CFrame).Position, {
						Character = scene.Owner,
						Group = "Scene",
						Volume = if scene.Close then 1 else 0.5,
					})
				end,
			})
		end,
	} :: any
	stage.Swell = function(_, from, hush)
		if not scene.Close then
			return
		end
		for i = 0, SWELL_BEATS - 1 do
			local u = i / SWELL_BEATS
			table.insert(waiting, {
				At = from + (hush - from) * (1 - (1 - u) ^ SWELL_RUSH),
				Act = function()
					Sounds.play("SwellBeat", nil, { Volume = 0.25 + 0.75 * u, Pitch = 0.7 + 0.6 * u })
				end,
			})
		end
		table.insert(waiting, {
			At = hush,
			Act = function()
				Sounds.cut("Scene")
			end,
		})
	end
	stage.Blow = function(self, name, at)
		self:Sound(name, at)
		self:Sound("SceneTail", at + TAIL_AFTER)
	end
	running = {
		Stage = stage,
		Entry = entry,
		Maid = maid,
		Draws = {},
		Beats = {},
		Faces = {},
		Placed = {},
		Set = nil,
		LensAt = lensAt,
		Tools = ShotTools.equip(stage, entry.Seconds),
		Waiting = waiting,
		Passed = passed,
	}
	return running
end

-- Only now all holds of the shot are known, and with them when something really happens.
local function startWaiting(running: Running)
	local waiting = running.Waiting
	if not waiting then
		return
	end
	for _, one in waiting do
		local thread = task.delay(math.max(0, running.Tools.outer(one.At) - running.Passed), one.Act)
		running.Maid:Add(function()
			pcall(task.cancel, thread)
		end)
	end
	running.Waiting = nil
end

-- The shot as it counts itself: without the time it stands still.
function SceneStage.entry(running: Running): ShotList.Entry
	local seconds = math.max(0.01, running.Tools.Seconds)
	if running.Entry.Seconds ~= seconds then
		running.Entry = table.clone(running.Entry)
		running.Entry.Seconds = seconds
	end
	return running.Entry
end

local function faceAt(list: { { At: number, Face: string } }?, t: number): string?
	local face: string?
	for _, one in list or {} :: { { At: number, Face: string } } do
		if t >= one.At then
			face = one.Face
		end
	end
	return face
end

--[[
	Puts everything where it is `raw` seconds after the shot began. given: the real bodies are back, so the doubles stay
	away. Returns the first problem of the plug-in's drawing, if any.
]]
function SceneStage.step(running: Running, raw: number, given: boolean): string?
	local stage, entry = running.Stage, SceneStage.entry(running)
	startWaiting(running)
	local t = running.Tools.inner(raw)
	local problem: string?
	table.clear(running.Placed)
	for i = #running.Draws, 1, -1 do
		local ok, message: any = pcall(running.Draws[i], t)
		if not ok then
			problem = problem or tostring(message)
			table.remove(running.Draws, i) -- the rest of the shot goes on without it
		end
	end
	if not stage.Close or given then
		return problem
	end
	local poseTime = running.Tools.poseTime(t)
	for index, body in stage.Cast :: { [number]: Body } do
		local at, yaw = ShotList.stand(entry, index, t)
		local feet: CFrame? = running.Placed[index]
		if not feet and at then
			feet = if at == "Mark"
				then mark(index)
				else CFrame.new((at :: any)[1], (at :: any)[2], (at :: any)[3]) * CFrame.Angles(
					0,
					math.rad(yaw),
					0
				)
		end
		Doubles.place(body, if feet then stage.Origin * feet else nil)
		if feet then
			local beats = running.Beats[index]
			Doubles.pose(body, beats or { STILL }, poseTime, faceAt(running.Faces[index], t))
		end
	end
	return problem
end

function SceneStage.finish(running: Running)
	running.Maid:Clean()
end

return SceneStage
