--!strict
--[[
	Animator: plays poses on a body by writing Transform on its joints, Motor6D or AnimationConstraint.
	Runs in PreSimulation, after Roblox's own animations. Falls and shakes are put on
	top of it by Control/Overlay.

	Layers, low to high: Walk (idle, walk, sprint, from speed: Anim/Locomotion), Habit (standing around: Anim/Patience), Stance (block, carried props), Action
	(moves), Reaction (hits, falls), Scene. Lean, breath, flinch and face are added on top of whatever plays.
]]

local Bodies = require("../Bodies")
local Characters = require("../Characters")
local ClientTypes = require("../ClientTypes")
local Face = require("../Model/Face")
local KeyframeSampler = require("@game/ReplicatedStorage/Shared/Core/KeyframeSampler")
local Locomotion = require("./Locomotion")
local PoseLayers = require("@game/ReplicatedStorage/Shared/Core/PoseLayers")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rig = require("./Rig")
local SharedPoses = require("./SharedPoses")

type Body = ClientTypes.Body
type Pose = KeyframeSampler.Pose
type Anim = KeyframeSampler.Anim

export type Options = {
	Speed: number?,
	FadeSeconds: number?, -- default 0.08
	From: number?, -- start this many seconds in
	Upper: boolean?, -- arms, head and torso only while walking: the legs keep going
	Mirror: boolean?,
	Startup: number?, -- seconds: together with Seconds, bends time so that the animation's Contact falls here
	Seconds: number?, -- how long the whole thing lasts
	Of: string?, -- the character whose pose it is, if not their own: what a grabber does to whoever is held
	Hold: boolean?, -- stays in its last pose until stopped; otherwise it ends by itself
	Time: (() -> number)?, -- seconds into it, asked for every frame: an animation that follows something else than the clock
}

type Track = {
	Pose: string?, -- its name, if it has one
	Anim: Anim,
	StartedAt: number, -- the body's own time
	Options: Options,
	From: Pose?, -- what the layer showed before, fading out
	FromUntil: number,
	Weight: number,
	Lower: number, -- share of the legs
	StoppedAt: number?,
	FadeOut: number,
	Uploaded: AnimationTrack?,
}

type State = {
	Body: Body,
	Rig: Rig.Rig,
	Walk: Locomotion.State,
	Layers: { [string]: Track },
	Shown: { [string]: Pose }, -- last picture of each layer
	Flinch: { At: number, Pitch: number, Roll: number }?,
	Face: { Name: string, Until: number }?,
	Last: number,
}

local ORDER = { "Habit", "Stance", "Action", "Reaction", "Scene" }
local FADE = 0.08
local WALKING_SPEED = 2
local LEGS_PER_SECOND = 12 -- how fast the legs change between walking and the move
local FAR, VERY_FAR = 90, 220 -- studs: every second frame, every sixth

local Animator = {}

local states: { [Model]: State } = {}
local unknown: { [string]: boolean } = {}
local mirrored: { [Anim]: Anim } = {}
local frame = 0

------------------------------------------------------------------------------------------------
-- Finding poses
------------------------------------------------------------------------------------------------

-- A character's own pose, or the shared one. nil if nobody has it. Whoever has several styles (the attribute Style) may have
-- a pose for one of them only: Idle:Elder goes before Idle.
function Animator.find(character: string, name: string, model: Model?): Anim?
	local own = Characters.part(character, "Poses")
	local style = model and model:GetAttribute("Style")
	return (own and ((style and own[`{name}:{style}`]) or own[name])) or (SharedPoses :: any)[name]
end

local function lookUp(body: Body, name: string, of: string?): Anim?
	local anim = Animator.find(of or body.Character.Id, name, if of then nil else body.Model)
	if not anim and not unknown[name] then
		unknown[name] = true
		warn(`[Animator] nobody has a pose called {name}`)
	end
	return anim
end

-- A hand-made animation in Assets/Animations/<Character>/<Pose> is played by Roblox instead of ours.
local function uploaded(body: Body, name: string): AnimationTrack?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Animations")
	local mine = folder and folder:FindFirstChild(body.Character.Id)
	local animation = mine and mine:FindFirstChild(name)
	local animator = body.Humanoid:FindFirstChildOfClass("Animator")
	if animation and animation:IsA("Animation") and animator then
		local ok, track = pcall(animator.LoadAnimation, animator, animation)
		return if ok then track else nil
	end
	return nil
end

-- The same animation left for right.
function Animator.mirrored(anim: Anim): Anim
	if not mirrored[anim] then
		local other = table.clone(anim)
		other.Keyframes = KeyframeSampler.mirror(anim, anim.Name).Keyframes
		mirrored[anim] = other
	end
	return mirrored[anim]
end

local function stateOf(body: Body): State
	local state = states[body.Model]
	if not state then
		state = {
			Body = body,
			Rig = Rig.find(body.Model),
			Walk = Locomotion.new(),
			Layers = {},
			Shown = {},
			Flinch = nil,
			Face = nil,
			Last = Bodies.time(body),
		}
		states[body.Model] = state
	end
	return state
end

------------------------------------------------------------------------------------------------
-- Playing
------------------------------------------------------------------------------------------------

local function begin(state: State, layer: string, anim: Anim, options: Options, track: AnimationTrack?, pose: string?)
	local now = Bodies.time(state.Body)
	local fade = options.FadeSeconds or FADE
	local old = state.Layers[layer]
	if old and old.Uploaded then
		old.Uploaded:Stop(fade)
	end
	state.Layers[layer] = {
		Pose = pose,
		Anim = if options.Mirror then Animator.mirrored(anim) else anim,
		StartedAt = now - (options.From or 0),
		Options = options,
		From = if old then state.Shown[layer] else nil,
		FromUntil = now + fade,
		Weight = if old then old.Weight elseif fade <= 0 then 1 else 0,
		Lower = if old then old.Lower else 0,
		StoppedAt = nil,
		FadeOut = fade,
		Uploaded = track,
	}
	if track then
		track:Play(fade, 1, options.Speed or 1)
	end
end

-- Looks in the character's Poses first, then in SharedPoses. Unknown names warn once and play nothing.
function Animator.play(body: Body, pose: string, layer: string, options: Options?)
	local anim = lookUp(body, pose, options and options.Of)
	if anim then
		begin(stateOf(body), layer, anim, options or {}, uploaded(body, pose), pose)
	end
end

-- For animations that are in no Poses module: emotes from Modes.
function Animator.playAnim(body: Body, anim: Anim, layer: string, options: Options?)
	begin(stateOf(body), layer, anim, options or {}, nil)
end

function Animator.stop(body: Body, layer: string, fadeSeconds: number?)
	local state = states[body.Model]
	local track = state and state.Layers[layer]
	if track and not track.StoppedAt then
		track.StoppedAt = Bodies.time(body)
		track.FadeOut = math.max(fadeSeconds or 0.14, 0.001)
		if track.Uploaded then
			track.Uploaded:Stop(track.FadeOut)
		end
	end
end

function Animator.isPlaying(body: Body, layer: string): boolean
	local state = states[body.Model]
	return state ~= nil and state.Layers[layer] ~= nil
end

-- The name of the pose this layer shows, if it plays a named one.
function Animator.poseOf(body: Body, layer: string): string?
	local state = states[body.Model]
	local track = state and state.Layers[layer]
	return if track then track.Pose else nil
end

-- How far into its animation the track is, and whether it is over.
local function timeIn(track: Track, now: number): (number, boolean)
	local anim, o = track.Anim, track.Options
	if o.Time then
		return o.Time(), false
	end
	local t = (now - track.StartedAt) * (o.Speed or 1)
	local seconds = o.Seconds or anim.Length
	if o.Startup and o.Seconds and anim.Contact then
		return PoseLayers.bendTime(t, o.Startup, seconds, anim.Contact, anim.Length), t >= seconds
	elseif o.Seconds and anim.Length > 0 and not anim.Looped then
		t *= anim.Length / o.Seconds
	end
	return t, not anim.Looped and t >= anim.Length
end

-- The same, with how many seconds into it that layer is: for whatever moves together with a body and isn't part of it.
function Animator.playing(body: Body, layer: string): (string?, number)
	local state = states[body.Model]
	local track = state and state.Layers[layer]
	if not track or track.StoppedAt then
		return nil, 0
	end
	return track.Pose, (timeIn(track, Bodies.time(body)))
end

-- As the legs see it: a staircase is no jump. True for a moment after a jump of somebody else has begun.
function Animator.isAirborne(body: Body): boolean
	local state = states[body.Model]
	return state ~= nil and state.Walk.AirFor > 0
end

-- "Calm", "Shout", "Hurt", "Smug", "Shut", "Shock", "Grin". Without seconds it stays until the next one.
function Animator.face(body: Body, name: string, seconds: number?)
	stateOf(body).Face = { Name = name, Until = Bodies.time(body) + (seconds or math.huge) }
end

-- A short jerk away from a blow, on top of everything else.
function Animator.flinch(body: Body, direction: Vector3, strength: number)
	local own = body.Root.CFrame:VectorToObjectSpace(direction)
	stateOf(body).Flinch = { At = Bodies.time(body), Pitch = -own.Z * 26 * strength, Roll = -own.X * 22 * strength }
end

------------------------------------------------------------------------------------------------
-- One frame
------------------------------------------------------------------------------------------------

local function faceAt(anim: Anim, t: number): string?
	local name: string?
	for _, entry in anim.Faces or {} :: { { any } } do
		if t >= entry[1] then
			name = entry[2]
		end
	end
	return name
end

-- Puts one layer on the pose below it. Returns the new pose and the face it asks for.
local function layerOver(state: State, layer: string, below: Pose, now: number, dt: number): (Pose, string?)
	local track = state.Layers[layer]
	if not track then
		return below, nil
	end
	local t, over = timeIn(track, now)
	if over and not track.Options.Hold and not track.StoppedAt then
		track.StoppedAt = now
		track.FadeOut = 0.14
	end
	if track.StoppedAt then
		track.Weight = math.max(0, 1 - (now - track.StoppedAt) / track.FadeOut)
		if track.Weight <= 0 then
			state.Layers[layer] = nil
			return below, nil
		end
	else
		local fade = track.Options.FadeSeconds or FADE
		track.Weight = if fade <= 0 then 1 else math.min(1, track.Weight + dt / fade)
	end
	local walking = track.Options.Upper == true and state.Walk.Speed > WALKING_SPEED
	local legs = if walking then 0 else 1
	track.Lower += math.clamp(legs - track.Lower, -LEGS_PER_SECOND * dt, LEGS_PER_SECOND * dt)

	local pose = KeyframeSampler.sample(track.Anim, t)
	local from = track.From
	if from and now < track.FromUntil then
		local share = 1 - (track.FromUntil - now) / (track.Options.FadeSeconds or FADE)
		pose = PoseLayers.cover(from, pose, share, share)
	end
	state.Shown[layer] = pose
	if track.Uploaded then
		return below, faceAt(track.Anim, t)
	end
	local smooth = track.Weight * track.Weight * (3 - 2 * track.Weight)
	local lower = if track.Options.Upper then math.min(smooth, track.Lower) else smooth
	return PoseLayers.cover(below, pose, smooth, lower), if track.StoppedAt then nil else faceAt(track.Anim, t)
end

local function update(state: State, dt: number)
	local body = state.Body
	local now = Bodies.time(body)
	local own = math.max(0, now - state.Last)
	state.Last = now
	local character = body.Character.Id
	local pose = Locomotion.pose(state.Walk, body, own, function(name)
		return Animator.find(character, name, body.Model)
	end)
	local face: string?
	for _, layer in ORDER do
		local wanted
		pose, wanted = layerOver(state, layer, pose, now, own)
		face = wanted or face
	end
	local flinch = state.Flinch
	if flinch then
		-- In real time: the jerk also shows while the two are frozen in hitstop.
		flinch.At += if own <= 0 then -dt else 0
		local t = now - flinch.At
		if t > 0.5 then
			state.Flinch = nil
		else
			local swing = math.exp(-9 * t) * math.cos(17 * t)
			PoseLayers.add(pose, "Waist", flinch.Pitch * swing, 0, flinch.Roll * swing)
			PoseLayers.add(pose, "Neck", flinch.Pitch * swing * 0.8, 0, flinch.Roll * swing * 0.8)
		end
	end
	Rig.write(state.Rig, pose)
	local asked = state.Face
	if asked and now < asked.Until then
		face = asked.Name
	end
	Face.show(body.Model, face or "Calm")
end

-- Every frame, by AnimatorSystem, in PreSimulation.
function Animator.step(dt: number)
	frame += 1
	local eye = workspace.CurrentCamera.CFrame.Position
	for id, body in Bodies.all() do
		local distance = (body.Root.Position - eye).Magnitude
		local every = if body.IsLocal or distance < FAR then 1 elseif distance < VERY_FAR then 2 else 6
		if (frame + id) % every == 0 then
			update(stateOf(body), dt * every)
		end
	end
end

function Animator.forget(body: Body)
	states[body.Model] = nil
end

-- For previews, tests and scenes: put this exact pose on the joints now.
function Animator.apply(model: Model, character: string, pose: string, time: number)
	local anim = Animator.find(character, pose, model)
	if anim then
		Rig.write(Rig.find(model), KeyframeSampler.sample(anim, time))
		Face.show(model, faceAt(anim, time) or "Calm")
	end
end

-- The same with a pose somebody has already put together.
function Animator.applyPose(rig: Rig.Rig, pose: Pose, face: string?)
	Rig.write(rig, pose)
	Face.show(rig.Model, face or "Calm")
end

-- What `anim` shows at t: pose and face. For scenes, which blend by themselves.
function Animator.sample(anim: Anim, t: number): (Pose, string?)
	return KeyframeSampler.sample(anim, t), faceAt(anim, t)
end

return Animator
