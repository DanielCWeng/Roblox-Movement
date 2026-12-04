--[[
	AnimPlayer: plays the code-generated keyframe animations on any R15 rig by writing Motor6D.Transform
	every frame after Roblox's own animator runs (RunService.PreSimulation). Works on the local character,
	other players and server-owned dummies alike, and needs no uploaded assets.

	If Config.AnimationOverrides has an asset id for an animation, that uploaded animation is played through the
	Humanoid's Animator instead, sped up or slowed down to match the frame data.

	Animation time runs on the combat clock: slow motion slows it, hitstop freezes it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Sampler = require(Shared.Core.KeyframeSampler)
local Poses = require(Shared.Animations.Poses)
local Library = require(Shared.Animations.Library)

local AnimPlayer = {}

AnimPlayer.Priority = {
	Idle = 0,
	Block = 2,
	Action = 3,
	Reaction = 4,
}

local anims = Library.build(Config, Sampler, Poses)
AnimPlayer.library = anims

type Track = {
	name: string,
	anim: any,
	elapsed: number,
	speed: number,
	priority: number,
	weight: number,
	fadeIn: number,
	fadeOut: number,
	stopping: boolean,
	looped: boolean,
	holdAt: number?,
	holdFor: number,
	held: number,
	asset: AnimationTrack?,
	assetSpeed: number,
}

type Rig = {
	model: Model,
	joints: { [string]: Motor6D },
	tracks: { Track },
	frozenUntil: number,
	ownsBase: boolean,
	written: { [string]: boolean },
	animator: Animator?,
	assetCache: { [string]: AnimationTrack },
}

local rigs: { [Model]: Rig } = {}

local ASSET_PRIORITY = {
	[0] = Enum.AnimationPriority.Idle,
	[2] = Enum.AnimationPriority.Action,
	[3] = Enum.AnimationPriority.Action2,
	[4] = Enum.AnimationPriority.Action3,
}

local function getRig(model: Model): Rig?
	local rig = rigs[model]
	if rig then
		return rig
	end
	local joints = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Motor6D") and table.find(Sampler.Joints, d.Name) then
			joints[d.Name] = d
		end
	end
	if next(joints) == nil then
		return nil
	end
	local hum = model:FindFirstChildOfClass("Humanoid")
	rig = {
		model = model,
		joints = joints,
		tracks = {},
		frozenUntil = -math.huge,
		-- Models without Roblox's Animate script (the dummy) get their joints fully driven by us.
		ownsBase = model:FindFirstChild("Animate") == nil,
		written = {},
		animator = hum and hum:FindFirstChildOfClass("Animator") or nil,
		assetCache = {},
	}
	rigs[model] = rig
	return rig
end

local function overrideId(name: string): string?
	local id = Config.AnimationOverrides[name]
	if type(id) == "string" and id ~= "" then
		return id
	end
	return nil
end

local function poseToCFrame(j: { number }): CFrame
	return CFrame.new(j[4] or 0, j[5] or 0, j[6] or 0)
		* CFrame.Angles(math.rad(j[1] or 0), math.rad(j[2] or 0), math.rad(j[3] or 0))
end

-- Play an animation.
--   opts.Length     target length in combat seconds (defaults to the animation's own length)
--   opts.Priority   AnimPlayer.Priority value (default Action); a new track replaces others at the same priority
--   opts.Looped     override looping
--   opts.HoldAt     pause the animation at this many seconds (its own time) ...
--   opts.HoldFor    ... for this many combat seconds (used for the passive's extra startup)
--   opts.StartAt    start this many combat seconds in (to catch up with a late server event)
function AnimPlayer.play(model: Model, name: string, opts: { [string]: any }?): Track?
	local o = opts or {}
	local rig = getRig(model)
	local anim = anims[name]
	if not rig or not anim then
		if not anim then
			warn("[AnimPlayer] unknown animation", name)
		end
		return nil
	end
	local priority = o.Priority or AnimPlayer.Priority.Action
	for _, t in rig.tracks do
		if t.priority == priority and not t.stopping then
			t.stopping = true
		end
	end
	local length = o.Length or anim.Length
	local speed = if length > 0 then anim.Length / length else 1
	local track: Track = {
		name = name,
		anim = anim,
		elapsed = 0,
		speed = speed,
		priority = priority,
		weight = 0,
		fadeIn = o.FadeIn or Config.Animation.FadeInSeconds,
		fadeOut = o.FadeOut or Config.Animation.FadeOutSeconds,
		stopping = false,
		looped = if o.Looped ~= nil then o.Looped else anim.Looped,
		holdAt = o.HoldAt,
		holdFor = o.HoldFor or 0,
		held = 0,
		asset = nil,
		assetSpeed = 1,
	}
	if o.StartAt and o.StartAt > 0 then
		track.elapsed = o.StartAt * speed
		track.weight = 1
	end

	-- Hand-made override?
	local id = overrideId(name)
	if id and rig.animator then
		local at = rig.assetCache[name]
		if not at then
			local a = Instance.new("Animation")
			a.AnimationId = id
			local ok, loaded = pcall(function()
				return (rig.animator :: Animator):LoadAnimation(a)
			end)
			if ok and loaded then
				at = loaded
				rig.assetCache[name] = loaded
			end
		end
		if at then
			at.Priority = ASSET_PRIORITY[priority] or Enum.AnimationPriority.Action
			at.Looped = track.looped
			local assetLen = if at.Length > 0 then at.Length else anim.Length
			track.assetSpeed = assetLen / math.max(length, 1e-3)
			at:Play(track.fadeIn, 1, track.assetSpeed * CombatClock.scale())
			track.asset = at
		end
	end

	table.insert(rig.tracks, track)
	return track
end

function AnimPlayer.stop(model: Model, name: string?, fade: number?)
	local rig = rigs[model]
	if not rig then
		return
	end
	for _, t in rig.tracks do
		if name == nil or t.name == name then
			t.stopping = true
			if fade then
				t.fadeOut = fade
			end
		end
	end
end

-- Stop every track at or above a priority.
function AnimPlayer.stopPriority(model: Model, minPriority: number, fade: number?)
	local rig = rigs[model]
	if not rig then
		return
	end
	for _, t in rig.tracks do
		if t.priority >= minPriority then
			t.stopping = true
			if fade then
				t.fadeOut = fade
			end
		end
	end
end

function AnimPlayer.isPlaying(model: Model, name: string): boolean
	local rig = rigs[model]
	if not rig then
		return false
	end
	for _, t in rig.tracks do
		if t.name == name and not t.stopping then
			return true
		end
	end
	return false
end

-- Hitstop: freeze this model's animations for `seconds` of combat time.
function AnimPlayer.freeze(model: Model, seconds: number)
	local rig = getRig(model)
	if rig then
		rig.frozenUntil = math.max(rig.frozenUntil, CombatClock.now() + seconds)
	end
end

local function step(dt: number)
	local now = CombatClock.now()
	local scale = CombatClock.scale()
	for model, rig in rigs do
		if model.Parent == nil then
			rigs[model] = nil
			continue
		end
		local frozen = now < rig.frozenUntil
		local mdt = if frozen then 0 else dt * scale

		-- Advance tracks.
		for i = #rig.tracks, 1, -1 do
			local t = rig.tracks[i]
			if t.holdAt and t.held < t.holdFor and t.elapsed >= t.holdAt then
				t.held += mdt
			else
				t.elapsed += mdt * t.speed
			end
			if not t.looped and t.elapsed >= t.anim.Length then
				t.stopping = true
			end
			if t.stopping then
				t.weight -= if t.fadeOut > 0 then dt * scale / t.fadeOut else 1
			else
				t.weight = math.min(1, t.weight + (if t.fadeIn > 0 then dt * scale / t.fadeIn else 1))
			end
			if t.asset then
				t.asset:AdjustSpeed(if frozen then 0 else t.assetSpeed * scale)
				if t.stopping and t.asset.IsPlaying then
					t.asset:Stop(t.fadeOut)
				end
			end
			if t.weight <= 0 and t.stopping then
				table.remove(rig.tracks, i)
			end
		end

		-- Compose code-generated tracks (lowest priority first).
		table.sort(rig.tracks, function(a, b)
			return a.priority < b.priority
		end)
		local poses = {}
		for _, t in rig.tracks do
			if not t.asset and t.weight > 0 then
				table.insert(poses, { pose = Sampler.sample(t.anim, math.min(t.elapsed, t.anim.Length)), w = math.clamp(t.weight, 0, 1) })
			end
		end
		local written = {}
		if #poses > 0 then
			for name, motor in rig.joints do
				local cf = if rig.ownsBase then CFrame.identity else motor.Transform
				local touched = false
				for _, p in poses do
					local j = p.pose[name]
					if j then
						cf = cf:Lerp(poseToCFrame(j), p.w)
						touched = true
					end
				end
				if touched then
					motor.Transform = cf
					written[name] = true
				end
			end
		end
		-- Joints we drove last frame but not this one return to rest on rigs we fully own.
		if rig.ownsBase then
			for name in rig.written do
				if not written[name] and rig.joints[name] then
					rig.joints[name].Transform = CFrame.identity
				end
			end
		end
		rig.written = written
	end
end

function AnimPlayer.init()
	RunService.PreSimulation:Connect(step)
end

return AnimPlayer
