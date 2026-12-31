--!strict
--[[
	Doubles: the figures of a scene. Whoever is in a scene sees copies of everybody in it, which can be put
	anywhere without asking who controls their physics; the real bodies are invisible meanwhile, on this client only.
]]

local Animator = require("../Anim/Animator")
local Bodies = require("../Bodies")
local Characters = require("../Characters")
local ClientTypes = require("../ClientTypes")
local KeyframeSampler = require("@game/ReplicatedStorage/Shared/Core/KeyframeSampler")
local PoseLayers = require("@game/ReplicatedStorage/Shared/Core/PoseLayers")
local Rig = require("../Anim/Rig")

type Body = ClientTypes.Body
type Pose = KeyframeSampler.Pose

export type Beat = { Pose: string, At: number, Speed: number, Fade: number, Mirror: boolean, From: number }

local AWAY = CFrame.new(0, 12000, 0)
-- Nobody who stands still is a statue: chest, head and shoulders move a little on top of every pose. Degrees and a rate.
local BREATHS = 2.4 -- radians a second
local CHEST, NOD, SHOULDER, SWAY = 1.6, 1.1, 1.8, 0.9

local Doubles = {}

local hidden: { [Body]: { any } } = {} -- parts and decals
local quiet: { [Body]: { any } } = {} -- emitters and writing that were on
local reasons: { [Body]: { [string]: true } } = {}
local rigs: { [Model]: Rig.Rig } = setmetatable({}, { __mode = "k" }) :: any

-- Is this body part of a scene that is on this screen? Then nothing of the fight is drawn for it.
function Doubles.isCovered(body: Body): boolean
	return hidden[body] ~= nil
end

-- why: whoever hides somebody shows them again themselves. Two may want it at once: they are back when nobody does any more.
function Doubles.hide(body: Body, why: string)
	local all = reasons[body] or {}
	reasons[body] = all
	all[why] = true
	if hidden[body] then
		return
	end
	local parts: { any } = {}
	local silenced: { any } = {}
	for _, item in body.Model:GetDescendants() do
		if item:IsA("BasePart") or item:IsA("Decal") then
			table.insert(parts, item)
		elseif
			(
				item:IsA("ParticleEmitter")
				or item:IsA("Trail")
				or item:IsA("Beam")
				or item:IsA("BillboardGui")
				or item:IsA("SurfaceGui") -- writing stays readable on a part one can't see
			) and (item :: any).Enabled
		then
			(item :: any).Enabled = false
			table.insert(silenced, item)
		end
	end
	hidden[body], quiet[body] = parts, silenced
end

function Doubles.unhide(body: Body, why: string)
	local all = reasons[body]
	if not all then
		return
	end
	all[why] = nil
	if next(all) then
		return
	end
	for _, part in (hidden[body] or {}) :: { any } do
		part.LocalTransparencyModifier = 0
	end
	for _, item in (quiet[body] or {}) :: { any } do
		item.Enabled = true
	end
	hidden[body], quiet[body], reasons[body] = nil, nil, nil
end

-- Every frame: Roblox sets the local character's transparency itself, so it has to be said again each time.
function Doubles.step()
	for body, parts in hidden do
		if not body.Model.Parent then -- left the game, or a figure whose time was up
			hidden[body], quiet[body], reasons[body] = nil, nil, nil
			continue
		end
		for _, part in parts do
			part.LocalTransparencyModifier = 1
		end
	end
end

function Doubles.make(body: Body, folder: Instance, maid: ClientTypes.Maid): Body
	local double = Bodies.double(body, folder, maid)
	for _, item in double.Model:GetDescendants() do
		if item:IsA("BasePart") or item:IsA("Decal") then
			(item :: any).LocalTransparencyModifier = 0
		elseif item:IsA("BillboardGui") then
			item:Destroy()
		end
	end
	-- What a character changes about a copy of itself: somebody in a saddle stands in a scene of others.
	local costume: ClientTypes.Costume? = Characters.part(body.Character.Id, "Costume")
	if costume and costume.Double then
		costume.Double(double)
	end
	return double
end

function Doubles.feet(body: Body): number
	return body.Humanoid.HipHeight + body.Root.Size.Y / 2
end

function Doubles.place(double: Body, feet: CFrame?)
	double.Root.CFrame = if feet then feet * CFrame.new(0, Doubles.feet(double), 0) else AWAY
end

local function sample(double: Body, beat: Beat, t: number): (Pose, string?)
	local character, model = double.Character.Id, double.Model
	local anim = Animator.find(character, beat.Pose, model) or Animator.find(character, "Idle", model)
	assert(anim)
	local shown = if beat.Mirror then Animator.mirrored(anim) else anim
	return Animator.sample(shown, math.max(0, t - beat.At) * beat.Speed + beat.From)
end

local function breathe(pose: Pose, t: number, own: number)
	local air = math.sin(t * BREATHS + own)
	local sway = math.sin(t * BREATHS * 0.43 + own * 2)
	PoseLayers.add(pose, "Waist", CHEST * air, SWAY * sway, 0)
	PoseLayers.add(pose, "Neck", -NOD * air, 0, SWAY * sway)
	PoseLayers.add(pose, "LeftShoulder", 0, 0, -SHOULDER * air)
	PoseLayers.add(pose, "RightShoulder", 0, 0, SHOULDER * air)
end

-- What these beats show at t: the last one that has begun, faded over the one before. The same for the same t.
function Doubles.pose(double: Body, beats: { Beat }, t: number, face: string?)
	local index = 1
	for i, beat in beats do
		if t >= beat.At then
			index = i
		end
	end
	local beat = beats[index]
	local pose, wanted = sample(double, beat, t)
	if index > 1 and t < beat.At + beat.Fade then
		local before = sample(double, beats[index - 1], t)
		local u = (t - beat.At) / beat.Fade
		u = u * u * (3 - 2 * u)
		pose = PoseLayers.cover(before, pose, u, u)
	end
	pose = table.clone(pose)
	breathe(pose, t, double.Id % 7)
	local rig = rigs[double.Model]
	if not rig then
		rig = Rig.find(double.Model)
		rigs[double.Model] = rig
	end
	Animator.applyPose(rig, pose, face or wanted)
end

return Doubles
