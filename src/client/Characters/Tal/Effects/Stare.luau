--!strict
--[[
	The Stare: over his head two large eyes open, slowly, for as long as one has to turn away. For whoever would be held the picture turns
	ember at the edge as long as they look at him, and is itself again as soon as they don't. Whoever has looked away in time
	is wearing dark glasses for a moment.
]]

local Bodies = require("../../../Bodies")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Props = require("../Props")
local Report = require("../../../Control/Report")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local COVERS = 8 -- frame at which his hand is in front of his eyes
local OPEN_FRAMES = 14 -- how long they stay open
local EYE = Vector3.new(3, 1.9, 0.35)
local APART, HIGH = 1.9, 4.6 -- studs from the middle, and over the middle of his body
local HEARD_AFTER = 0.2 -- seconds: the server hears about a turn of the head a little later

type Eyes = { Model: Model, Place: (at: CFrame, open: number) -> () }

local function make(size: number): Eyes
	local model = Instance.new("Model")
	model.Name = "Eyes"
	local list = {}
	for side = -1, 1, 2 do
		local function add(shape: Build.Shape, dims: Vector3, color: Color3, isLit: boolean?): BasePart
			local part = Build.part(shape, dims * size, CFrame.identity, color, {
				Anchored = true,
				Shadow = false,
				Material = if isLit then Enum.Material.Neon else nil,
			})
			part.Parent = model
			return part
		end
		table.insert(list, {
			Side = side,
			Socket = add("Ball", EYE * Vector3.new(1.22, 1.3, 0.6), Look.Ink),
			White = add("Ball", EYE, Look.Paper, true),
			Iris = add("Ball", Vector3.new(1.25, 1.25, 0.5), Look.Ember, true),
			Pupil = add("Ball", Vector3.new(0.6, 0.6, 0.6), Look.Ink),
			Brow = add("Block", Vector3.new(3.2, 0.5, 0.5), Look.Ink),
		})
	end
	return {
		Model = model,
		Place = function(at, open)
			for _, eye in list do
				local place = at
					* CFrame.new(APART * eye.Side * size, 0, 0)
					* CFrame.Angles(0, 0, math.rad(-7 * eye.Side))
				local high = math.max(0.06, EYE.Y * open)
				local seen = math.min(1.25, high * 0.96)
				eye.Socket.Size = Vector3.new(EYE.X * 1.2, high + 0.5, EYE.Z * 0.6) * size
				eye.Socket.CFrame = place * CFrame.new(0, 0, 0.08 * size)
				eye.White.Size = Vector3.new(EYE.X, high, EYE.Z) * size
				eye.White.CFrame = place
				eye.Iris.Size = Vector3.new(1.25, seen, 0.5) * size
				eye.Iris.CFrame = place * CFrame.new(-0.1 * eye.Side * size, 0, 0)
				eye.Pupil.Size = Vector3.new(0.6, math.min(0.6, seen * 0.9), 0.62) * size
				eye.Pupil.CFrame = eye.Iris.CFrame
				eye.Brow.CFrame = place * CFrame.new(0, (high / 2 + 0.62) * size, 0)
			end
		end,
	}
end

-- Whether this player would be held if the eyes opened now.
local function isLooking(cue: Cue, params: any): boolean
	local way = cue.Body.Root.Position - workspace.CurrentCamera.CFrame.Position
	local look = workspace.CurrentCamera.CFrame.LookVector
	return math.deg(Look.flat(look):Angle(Look.flat(way))) <= params.Looks
end

local WARNED = { TintColor = Color3.fromRGB(255, 196, 150), Contrast = 0.12, Saturation = -0.25 }

local function stares(cue: Cue)
	local move = cue.Move
	if not move then
		return
	end
	local startup, params: any = move.Startup, move.Params
	local me = Bodies.mine()
	local concerns = me ~= nil
		and me ~= cue.Body
		and (me.Root.Position - cue.Body.Root.Position).Magnitude <= params.Range
		and not Bodies.together(me, cue.Body)
	if me ~= cue.Body then
		Report.judged((startup + move.Active) / 60 + HEARD_AFTER)
	end
	local isRound = params.Front >= 180
	Look.sound("EyesClosed", cue.Body.Root)
	cue:Wait(COVERS)
	local eyes = make(if isRound then 1.5 else 1.1)
	Look.put(eyes.Model, cue.Maid)
	local reason = "TalStare" .. cue.Body.Id
	if concerns then
		cue.Maid:Add(function()
			Fx.tint(reason, nil, 0.2)
		end)
	end
	local wasLooking = false
	local shows = startup - COVERS + OPEN_FRAMES
	cue.Maid:Add(Hands.draw(cue.Body, shows, function(frame)
		local before = startup - COVERS
		local t = frame / before
		-- A slit first, that grows; the last quarter goes quickly.
		local open = if frame < before then 0.05 + 0.3 * t ^ 2 else 1 - ((frame - before) / OPEN_FRAMES) ^ 3
		local tremble = if frame < before then 0.05 * math.sin(frame * 2.4) * t else 0
		local middle = cue.Body.Root.Position + Vector3.new(tremble, HIGH + (if isRound then 1.2 else 0), 0)
		local ahead = if isRound
			then Look.flat(workspace.CurrentCamera.CFrame.Position - middle)
			else Look.flat(cue.Body.Root.CFrame.LookVector)
		eyes.Place(CFrame.lookAlong(middle, ahead) * CFrame.Angles(math.rad(-8), 0, 0), math.max(0, open))
		if concerns then
			local looking = frame < before + 4 and isLooking(cue, params)
			if looking ~= wasLooking then
				wasLooking = looking
				Fx.tint(reason, if looking then WARNED else nil, 0.12)
			end
		end
	end, function()
		eyes.Model:PivotTo(Pool.Away)
	end))
	cue:Wait(startup - COVERS)
	local root = cue.Body.Root.CFrame
	Look.sound("EyesOpen", cue.Body.Root)
	Look.glint(Hands.limb(cue.Body, "Head").Position + root.LookVector * 0.8, 5, 0.35, Look.Paper)
	if isRound then
		Fx.ring(Fx.down(Hands.feet(cue.Body) + Vector3.new(0, 0.6, 0)), 40, 0.4, Look.Ember)
	else
		Fx.streaks(root * CFrame.new(0, 1.6, -1), 9, 24, Look.Ember)
		Fx.ring(root * CFrame.new(0, 1.6, -2), 9, 0.3, Look.Paper)
	end
end

-- Held: rings round the head, one after the other, as in somebody who has been hypnotised.
local RINGS, RING_SECONDS = 3, 0.5
local function held(cue: Cue)
	local victim = cue.Victim
	if not victim then
		return
	end
	for i = 0, RINGS - 1 do
		local frame = Pool.take("Cylinder", Vector3.one * 0.05, Pool.Away, {
			Color = if i % 2 == 0 then Look.Ember else Look.Paper,
			Material = Enum.Material.Neon,
			Transparency = 0.35,
		})
		Timeline.add(RING_SECONDS, function(t)
			local head = Hands.limb(victim, "Head").Position + Vector3.new(0, 1.5 - 1.1 * t, 0)
			local wide = 0.6 + 3.2 * math.sin(t * math.pi)
			frame.Size = Vector3.new(0.08, wide, wide)
			frame.CFrame = CFrame.new(head) * CFrame.Angles(0.2 * math.sin(t * 8), 0, math.pi / 2)
		end, function()
			Pool.give(frame)
		end, i * 0.16)
	end
	Look.sound("Caught", victim.Root)
end

local GLASSES_SECONDS = 1.1
local function lookedAway(cue: Cue)
	local victim = cue.Victim
	if not victim then
		return
	end
	local glasses = Props.glasses(1.5)
	glasses.Parent = workspace:FindFirstChild("Effects")
	Look.sound("NiceGlasses", victim.Root)
	Timeline.add(GLASSES_SECONDS, function(t)
		local drop = 3 * math.max(0, 1 - t * 5) ^ 2
		local lifts = 2.4 * math.max(0, (t - 0.85) / 0.15) ^ 2
		glasses:PivotTo(Hands.limb(victim, "Head").CFrame * CFrame.new(0, 0.08 + drop + lifts, -0.72))
	end, function()
		glasses:Destroy()
	end)
end

return {
	Stare = stares,
	EverybodyLook = stares,
	StareHit = held,
	EverybodyLookHit = held,
	LookedAway = lookedAway,
}
