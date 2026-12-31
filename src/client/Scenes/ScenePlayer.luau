--!strict
--[[
	ScenePlayer: shows cutscenes: camera, letterbox, titles, stages, worlds.
	Follows the server's start time, joins late scenes in the middle, always gives the camera back. docs/v3/CUTSCENES.md

	The caster and the victims see the scene through its camera, with doubles. Everybody else keeps their own view and sees the
	real figures do it, with the same stage functions (Stage.Close is false for them).
]]

local Animator = require("../Anim/Animator")
local Bodies = require("../Bodies")
local Build = require("../Model/Build")
local Camera = require("../View/Camera")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Doubles = require("./Doubles")
local Events = require("../Events")
local Fx = require("../Fx/Fx")
local Input = require("../Control/Input")
local Interior = require("./Interior")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Outfits = require("../Model/Outfits")
local PlugIns = require("../Characters")
local SceneRules = require("@game/ReplicatedStorage/Shared/Core/SceneRules")
local SceneStage = require("./SceneStage")
local Settings = require("../Modes/Settings")
local SharedScenes = require("./SharedScenes")
local SharedStage = require("./SharedStage")
local ShotList = require("@game/ReplicatedStorage/Shared/Core/ShotList")
local Sounds = require("../Sound/Sounds")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")
local Types = require("@game/ReplicatedStorage/Shared/Types")
local Whose = require("../Fx/Whose")

type Body = ClientTypes.Body
type Playing = SceneStage.Scene & {
	Id: number,
	Name: string,
	List: { ShotList.Entry },
	Timing: Types.SceneTiming,
	Ids: { number },
	StartedAt: number, -- server time
	Slot: number?, -- of the domain it opens
	Place: CFrame, -- the origin on the map
	Shot: SceneStage.Running?,
	ShotIndex: number,
	Mirrored: boolean, -- something is in the way of this shot's camera
	Reach: number, -- 1, or less: how far from what it looks at the camera may be
	Aside: { [Body]: boolean }, -- people who aren't in the scene and would stand in front of its camera
	Words: { { At: number, Say: () -> () } }, -- title and line of this shot, until it is this far (Shot.TitleAt, CaptionAt)
	Entered: boolean, -- the world has changed
	Free: boolean, -- the controls are back
	Given: boolean, -- the camera is back
	Elsewhere: boolean, -- the last picture was in a set, far away from everybody
}

local RULES = Config.Fight.Scenes
local HEARD_WITHIN = 80 -- studs at which outsiders read the lines
local LONG_FLIGHT = 12 -- studs a camera may travel in a shot with reduced motion
local CALM_FOV = 10
local BODY_WIDE = 1.8 -- studs from the middle of somebody to their hands
local WIDEST = 2.2 -- a phone on its side
local LEAST_SAID = 1.2 -- seconds a line stays, also over the next shot
local ELBOW_ROOM = 5 -- studs in front of the lens that are always kept free

local home = Instance.new("Folder") -- what every scene builds, a folder for each
home.Name = "Scenes"
home.Parent = workspace

local ScenePlayer = {}

local playing: { [number]: Playing } = {}
local own: Playing? -- the one that has this player's camera
local warned: { [string]: boolean } = {}

local function warnOnce(key: string, message: string)
	if not warned[key] then
		warned[key] = true
		warn(`[Scenes] {key}: {message}`)
	end
end

------------------------------------------------------------------------------------------------
-- Finding things
------------------------------------------------------------------------------------------------

local function sceneOf(owner: string, name: string): Types.Scene?
	local scenes = if owner == "Shared" then SharedScenes :: any else PlugIns.part(owner, "Scenes") :: any
	return scenes and scenes[name]
end

local function stagesOf(owner: string, name: string): { [string]: (ClientTypes.Stage) -> () }
	local stages = if owner == "Shared" then SharedStage :: any else PlugIns.part(owner, "Stage") :: any
	return (stages and stages[name]) or {}
end

local function timingOf(owner: string, name: string): Types.SceneTiming
	return if owner == "Shared" then (RULES.Shared :: any)[name] else Characters.get(owner).Scenes[name]
end

local function markOf(scene: Playing, name: string): number?
	local marks = if scene.Short then scene.Timing.ShortMarks else scene.Timing.Marks
	return marks[name]
end

local function vector(v: Types.Vec): Vector3
	return Vector3.new(v[1], v[2], v[3])
end

local function frameOf(view: ShotList.View, mirrored: boolean?, reach: number?, noRoll: boolean?): CFrame
	local pos, look = vector(view.Pos), vector(view.Look)
	local roll = if noRoll then 0 else view.Roll
	if mirrored then
		pos, look, roll = Vector3.new(-pos.X, pos.Y, pos.Z), Vector3.new(-look.X, look.Y, look.Z), -roll
	end
	pos = look + (pos - look) * (reach or 1)
	return CFrame.lookAt(pos, look) * CFrame.Angles(0, 0, math.rad(roll))
end

------------------------------------------------------------------------------------------------
-- Beginning and ending
------------------------------------------------------------------------------------------------

-- Nobody else may stand between the camera and what it looks at. Only for this viewer, and only as long as they do.
local function keepClear(scene: Playing, frame: CFrame?, fov: number, far: number)
	local tall = math.tan(math.rad(fov / 2))
	for _, body in Bodies.all() :: { [number]: Body } do
		local inside = table.find(scene.Ids, body.Id) ~= nil
		-- Figures that the scene has put up itself belong into its picture.
		local before = false
		if frame and not inside and not body.Model:IsDescendantOf(scene.Folder) then
			local at = frame:PointToObjectSpace(body.Root.Position)
			local depth = -at.Z
			before = depth > -BODY_WIDE
				and depth < far - BODY_WIDE
				and math.abs(at.X) < math.max(0, depth) * tall * WIDEST + BODY_WIDE
		end
		if before and not scene.Aside[body] then
			scene.Aside[body] = true
			Doubles.hide(body, "Aside")
		elseif scene.Aside[body] and not before then
			scene.Aside[body] = nil
			Doubles.unhide(body, "Aside")
		end
	end
end

-- During a wind-up nobody knows yet who will be a victim. A shot of it without the caster is about whoever really stands there.
local function aboutOthers(shot: Types.Shot): boolean
	return shot.WindUp == true and shot.Stand ~= nil and not shot.Stand[1]
end

local function handBack(scene: Playing, seconds: number)
	if scene.Close and not scene.Given then
		scene.Given = true
		keepClear(scene, nil, 70, 0)
		for _, id in scene.Ids do
			local body = Bodies.get(id)
			if body then
				Doubles.unhide(body, "Cast")
			end
		end
		for _, double in scene.Cast :: { [number]: Body } do
			Doubles.place(double, nil)
		end
		local mine = Bodies.mine()
		local towards = if mine and scene.Entered then mine.Root.CFrame.LookVector else nil
		Camera.give("Scene", if scene.Elsewhere then 0 else seconds, towards)
		Events.LetterboxChanged:Fire(false)
		Sounds.hush("Scene", false)
	end
end

local function leaveShot(scene: Playing)
	if scene.Shot then
		scene.Elsewhere = scene.Shot.Set ~= nil
		SceneStage.finish(scene.Shot)
	end
end

local function free(scene: Playing)
	if own == scene and not scene.Free then
		scene.Free = true
		Input.hold("Scene", false)
	end
end

-- The only way out, for every reason there is. Safe to call twice.
local function finish(scene: Playing)
	if playing[scene.Id] ~= scene then
		return
	end
	playing[scene.Id] = nil
	leaveShot(scene)
	handBack(scene, Config.Feel.Camera.SceneBlendSeconds)
	free(scene)
	if own == scene then
		own = nil
	end
	for _, id in scene.Ids do
		local body = Bodies.get(id)
		if body then
			Animator.stop(body, "Scene", 0.2)
		end
	end
	Fx.tint("Scene", nil, 0.2)
	scene.Maid:Clean()
end

local function gather(scene: Playing)
	for i, id in scene.Ids do
		local body = Bodies.get(id)
		if not body then
			scene.Cast[i] = nil
		elseif scene.Close then
			local double = scene.Cast[i]
			if not double or double.Id ~= id then
				scene.Cast[i] = Doubles.make(body, scene.Folder, scene.Maid)
				Doubles.hide(body, "Cast")
			end
		else
			scene.Cast[i] = body
		end
	end
end

local function open(message: any): Playing?
	local data = sceneOf(message.Owner, message.Name)
	if not data then
		return nil
	end
	local viewer = message.Viewer
	local late = workspace:GetServerTimeNow() - message.At
	local timing = timingOf(message.Owner, message.Name)
	local involved = viewer ~= "Watcher"
	local close = involved
		and Settings.get("Scenes") ~= "Off"
		and late < (timing.WindUp or 0) + RULES.LateSkipSeconds
		and not Camera.isTaken()
	local maid = Trove.new() :: any
	local folder = Instance.new("Folder")
	folder.Name = `{message.Owner}{message.Name}`
	folder.Parent = home
	maid:Add(folder)
	local scene: Playing
	scene = {
		Id = message.Scene,
		Owner = message.Owner,
		Name = message.Name,
		Cast = {},
		Folder = folder,
		Maid = maid,
		Memory = {},
		Short = message.Short,
		Viewer = viewer,
		Close = close,
		Origin = function()
			return if scene.Slot and scene.Entered then Interior.origin(scene.Slot) else scene.Place
		end,
		List = ShotList.of(data, message.Short),
		Timing = timing,
		Ids = message.Cast,
		StartedAt = message.At,
		Slot = message.Domain,
		Place = message.Origin,
		Shot = nil,
		ShotIndex = 0,
		Mirrored = false,
		Reach = 1,
		Aside = {},
		Words = {},
		Entered = false,
		Free = not involved,
		Given = false,
		Elsewhere = false,
	}
	playing[scene.Id] = scene
	gather(scene)
	if involved then
		own = scene
		Input.hold("Scene", true)
	end
	if close then
		Camera.take("Scene")
		Events.LetterboxChanged:Fire(true)
		Sounds.hush("Scene", true)
	end
	return scene
end

-- Other people's domains: the floor shows how far one has to run, and for how long one may.
local function warnAround(scene: Playing)
	local caster = scene.Cast[1]
	local mine = Bodies.mine()
	if not (caster and mine and scene.Timing.WindUp and scene.Slot) then
		return
	end
	local reach = Config.Fight.Domain.CastRadius
	local away = (mine.Root.Position - caster.Root.Position).Magnitude
	scene.Maid:Add(
		Fx.square(
			scene.Place,
			reach * 2,
			scene.Timing.WindUp,
			Build.rgb(caster.Character.Colors.Main),
			{ Danger = away <= reach and caster ~= mine }
		)
	)
end

function ScenePlayer.play(message: any)
	local known: Playing? = playing[message.Scene]
	if known and known.Viewer ~= message.Viewer then
		finish(known) -- was only watching the gesture, is a victim now
		known = nil
	end
	local scene: Playing
	if not known then
		for _, other in playing do
			if message.Viewer ~= "Watcher" and other == own then
				finish(other)
			end
		end
		local made = open(message)
		if not made then
			return
		end
		scene = made
		if scene.Viewer == "Watcher" then
			warnAround(scene)
		end
	else
		scene = known
		-- More people are in it now, it became the short version, or it was skipped forward.
		scene.Ids, scene.Short, scene.StartedAt = message.Cast, message.Short, message.At
		scene.List = ShotList.of(sceneOf(scene.Owner, scene.Name) :: Types.Scene, scene.Short)
		gather(scene)
	end
	local caster = scene.Cast[1]
	if scene.Slot and scene.Name == "ClashEnd" and caster then
		Interior.won(scene.Slot, caster.Character.Id)
	elseif scene.Slot and scene.Owner ~= "Shared" then
		local eye = workspace.CurrentCamera.CFrame.Position
		if caster and (scene.Close or (scene.Place.Position - eye).Magnitude < Config.Fight.Domain.CastRadius * 2) then
			Interior.prepare(scene.Slot, caster.Character.Id)
		end
	end
end

function ScenePlayer.stop(id: number)
	local scene = playing[id]
	if scene then
		if scene.Slot and not scene.Entered then
			Interior.drop(scene.Slot)
		end
		finish(scene)
	end
end

function ScenePlayer.stopAll()
	for _, scene in table.clone(playing) do
		finish(scene)
	end
end

function ScenePlayer.isPlaying(): boolean
	return own ~= nil
end

-- Is a scene running that opens this slot, whoever is in it?
function ScenePlayer.opens(slot: number): boolean
	for _, scene in playing do
		if scene.Slot == slot then
			return true
		end
	end
	return false
end

-- The slot of the domain that the running scene opens.
function ScenePlayer.slot(): number?
	return if own then own.Slot else nil
end

-- May holding jump skip it? With other players in it, it is skipped once all of them hold.
function ScenePlayer.canSkip(): boolean
	return own ~= nil and own.Close and not own.Given
end

------------------------------------------------------------------------------------------------
-- One frame
------------------------------------------------------------------------------------------------

local sight = RaycastParams.new()
sight.FilterType = Enum.RaycastFilterType.Exclude

local function blocked(from: Vector3, to: Vector3): number
	local out: { Instance } = {}
	for _, name in { "Fighters", "Effects", "Scenes", "Domains", "Interiors" } do
		local folder = workspace:FindFirstChild(name)
		if folder then
			table.insert(out, folder)
		end
	end
	sight.FilterDescendantsInstances = out
	local way = to - from
	local hit = workspace:Raycast(from, way, sight)
	return if hit then math.max(0.25, ((hit.Position - from).Magnitude - 0.6) / way.Magnitude) else 1
end

-- Scenes on the map: if something stands between the camera and what it looks at, film from the other side, or closer.
local function clearView(scene: Playing, entry: ShotList.Entry)
	scene.Mirrored, scene.Reach = false, 1
	local shot = entry.Shot
	if not shot.From or (scene.Slot and scene.Entered) then
		return
	end
	local function worst(mirrored: boolean): number
		local least = 1
		for _, t in { 0, entry.Seconds } do
			local view = ShotList.view(entry, t) :: ShotList.View
			local frame = scene.Place * frameOf(view, mirrored)
			local look = vector(view.Look) * Vector3.new(if mirrored then -1 else 1, 1, 1)
			least = math.min(least, blocked(scene.Place * look, frame.Position))
		end
		return least
	end
	local straight = worst(false)
	if straight < 1 then
		local other = worst(true)
		scene.Mirrored = other > straight
		scene.Reach = math.max(other, straight)
	end
end

-- The camera, its lens, and how far away the thing is that it looks at.
local function lens(scene: Playing, entry: ShotList.Entry, t: number): (CFrame?, number, number)
	local view = ShotList.view(entry, t)
	if not view then
		return nil, 70, 0
	end
	local calm = Settings.get("Shake") <= 0
	if calm and entry.Shot.From and entry.Shot.To then
		local from, to = entry.Shot.From, entry.Shot.To
		if (vector(from.Pos) - vector(to.Pos)).Magnitude > LONG_FLIGHT then
			view = ShotList.view(entry, entry.Seconds) :: ShotList.View
		else
			view.Fov = from.Fov + math.clamp(view.Fov - from.Fov, -CALM_FOV, CALM_FOV)
		end
	end
	local origin = if scene.Shot and scene.Shot.Set then scene.Shot.Set else scene.Origin()
	if entry.Shot.OnVictim and scene.Viewer == "Victim" then
		local mine = Bodies.mine()
		local index = mine and table.find(scene.Ids, mine.Id)
		origin *= SceneStage.turnTo(index or 2)
	end
	local far = (vector(view.Pos) - vector(view.Look)).Magnitude * scene.Reach
	return origin * frameOf(view, scene.Mirrored, scene.Reach, calm), view.Fov, far
end

local function speakerOf(scene: Playing, shot: Types.Shot): Body?
	if shot.By then
		for _, body in scene.Cast :: { [number]: Body } do
			if body.Character.Id == shot.By then
				return body
			end
		end
	end
	return scene.Cast[1]
end

local function announce(scene: Playing, shot: Types.Shot, seconds: number)
	local caster = scene.Cast[1]
	local eye = workspace.CurrentCamera.CFrame.Position
	local near = scene.Free == false or (caster ~= nil and (caster.Root.Position - eye).Magnitude < HEARD_WITHIN)
	if not near then
		return
	end
	if shot.Caption then
		local speaker = speakerOf(scene, shot)
		local words = if speaker then Outfits.words(speaker, shot.Caption) else Names.text(shot.Caption)
		local at = shot.CaptionAt or 0
		table.insert(scene.Words, {
			At = at,
			Say = function()
				Events.Said:Fire(speaker, words, math.max(LEAST_SAID, seconds - at))
				if speaker then
					Sounds.voice(speaker, words, if scene.Close then "Scene" else nil)
				end
			end,
		})
	end
	local title = shot.Title
	if title and scene.Viewer ~= "Watcher" then
		table.insert(scene.Words, {
			At = shot.TitleAt or 0,
			Say = function()
				Events.Titled:Fire(title, nil)
			end,
		})
	end
end

local function enterShot(scene: Playing, index: number, t: number)
	leaveShot(scene)
	scene.ShotIndex = index
	table.clear(scene.Words)
	local entry = scene.List[index]
	local shot = entry.Shot
	if scene.Close then
		clearView(scene, entry)
	end
	local running: SceneStage.Running
	running = SceneStage.begin(scene, entry, function(at)
		local frame = lens(scene, if running then SceneStage.entry(running) else entry, at)
		return frame or workspace.CurrentCamera.CFrame
	end, t)
	scene.Shot = running
	local stage = stagesOf(scene.Owner, scene.Name)[shot.Name]
	if stage then
		local ok, problem: any = pcall(stage :: any, running.Stage)
		if not ok then
			warnOnce(`{scene.Owner}.{scene.Name}/{shot.Name}`, tostring(problem))
		end
	end
	if t < 0.5 then
		announce(scene, shot, entry.Seconds)
	end
	if not shot.From then
		handBack(scene, entry.Seconds - t)
	end
end

local function step(scene: Playing)
	local passed = workspace:GetServerTimeNow() - scene.StartedAt
	local length = ShotList.length(scene.List)
	if passed >= length then
		finish(scene)
		return
	end
	local involved = scene.Viewer ~= "Watcher"
	local swap = markOf(scene, "Swap") or (if scene.Owner == "Shared" and scene.Slot then 0 else nil)
	if swap and passed >= swap and not scene.Entered then
		if not involved then
			finish(scene) -- what follows happens somewhere else
			if scene.Slot then
				Interior.drop(scene.Slot)
			end
			return
		end
		scene.Entered = true
		if scene.Slot then
			ScenePlayer.WorldChanged(scene)
		end
	end
	if passed >= SceneRules.returnAt(scene.Timing, scene.Short, RULES.HandBack) then
		free(scene)
	end
	local index, t = ShotList.at(scene.List, passed)
	if index ~= scene.ShotIndex then
		enterShot(scene, index, t)
	end
	local shot = scene.Shot
	if shot then
		for i = #scene.Words, 1, -1 do
			local one = scene.Words[i]
			if one and shot.Tools.inner(t) >= one.At then
				table.remove(scene.Words, i)
				one.Say()
			end
		end
		local problem = SceneStage.step(shot, t, scene.Given)
		if problem then
			warnOnce(`{scene.Owner}.{scene.Name}/{shot.Entry.Shot.Name}`, problem)
		end
		local camera = workspace.CurrentCamera
		if scene.Close and not scene.Given then
			local frame, fov, far = lens(scene, SceneStage.entry(shot), shot.Tools.inner(t))
			if frame then
				keepClear(scene, frame, fov, if aboutOthers(shot.Entry.Shot) then ELBOW_ROOM else far)
				camera.CFrame, camera.FieldOfView = shot.Tools.view(t, frame, fov)
			end
		end
		shot.Tools.draw(t, camera.CFrame, camera.FieldOfView)
	end
end

-- The room of a domain becomes the place where the scene plays.
function ScenePlayer.WorldChanged(scene: any)
	if scene.Name == "ClashOpen" then
		Interior.enterClash(scene.Slot)
	else
		Interior.enter(scene.Slot)
	end
end

-- Every frame, by ScenesSystem, once Roblox's camera is done.
function ScenePlayer.step()
	Doubles.step()
	for _, scene in table.clone(playing) do
		local before = Whose.set(scene.Viewer == "Watcher")
		local ok, problem: any = pcall(step, scene)
		Whose.set(before)
		if not ok then
			warnOnce(`{scene.Owner}.{scene.Name}`, tostring(problem))
			finish(scene)
		end
	end
end

-- Not part of `step`, so that it works when step doesn't: half a second after the planned end everything is given back.
function ScenePlayer.watchdog()
	local now = workspace:GetServerTimeNow()
	for _, scene in table.clone(playing) do
		if now > scene.StartedAt + ShotList.length(scene.List) + RULES.WatchdogSeconds then
			finish(scene)
		end
	end
end

return ScenePlayer
