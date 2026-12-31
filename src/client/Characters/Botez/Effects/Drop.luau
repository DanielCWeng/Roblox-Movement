--!strict
--[[
	The Drop. Everything goes quiet: the colours thin out, and a ring of bars sinks from as far as it will reach towards her
	feet. It is there for the others: inside it you have to be in the air when it arrives. Then the bass, once.
]]

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Quality = require("../../../Fx/Quality")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local HUSH = "TheDrop"
local HEARD_WITHIN = 60 -- studs: farther away nothing goes quiet
local COLUMNS = 22
local LENS, LOW = 10, 1.6 -- so near to the camera they stay so low that one sees over them
local QUIET = { Saturation = -0.45, Brightness = -0.04, Contrast = 0.1 }

local function near(at: Vector3): boolean
	return (workspace.CurrentCamera.CFrame.Position - at).Magnitude < HEARD_WITHIN
end

-- The bass: columns that shoot out of the floor all over the circle and fall back one after the other.
local function lift(floor: Vector3, radius: number)
	local count = math.floor(COLUMNS * Quality.at(floor))
	local lens = workspace.CurrentCamera.CFrame.Position
	for i = 1, count do
		local angle, far = i * 2.4, radius * math.sqrt((i - 0.4) / count)
		local part = Pool.take("Block", Vector3.one * 0.05, Pool.Away, {
			Color = if i % 4 == 0 then Look.Paper elseif i % 2 == 0 then Look.Teal else Look.Pink,
			Material = Enum.Material.Neon,
		})
		local at = CFrame.new(floor) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -far)
		local high = if (at.Position - lens).Magnitude < LENS then LOW else 11 - far * 0.4
		Timeline.add(0.5, function(t)
			local tall = high * (if t < 0.22 then Look.out(t / 0.22) else 1 - Look.smooth((t - 0.22) / 0.78)) + 0.05
			local wide = 0.75 * (1 - t * 0.6)
			part.Size = Vector3.new(wide, tall, wide)
			part.CFrame = at * CFrame.new(0, tall / 2, 0)
		end, function()
			Pool.give(part)
		end, far * 0.006)
	end
end

local function drop(cue: Cue)
	local body, move = cue.Body, cue.Move :: any
	if not move then
		return
	end
	local radius = move.Hit.Shape.Radius
	local seconds = move.Startup / 60
	local isNear = near(body.Root.Position)
	local function loud()
		Sounds.hush(HUSH, false)
		Fx.tint(HUSH, nil, 0.08)
	end
	cue:Wait(4)
	if isNear then
		Sounds.hush(HUSH, true)
		Fx.tint(HUSH, QUIET, 0.15)
		cue.Maid:Add(loud)
	end
	local floor = Hands.feet(body)
	cue.Maid:Add(Fx.square(Fx.down(floor + Vector3.new(0, 0.15, 0)), radius * 2, seconds, Look.Pink, { Danger = true }))
	-- The clock everybody can read: it arrives as the bass does.
	cue.Maid:Add(
		Look.ring(floor, radius, 1.4, (move.Startup - 4) / 60, { High = 1.5, Count = 40, Fades = false }, function(t)
			return t * t
		end)
	)
	Look.sound("DropBuilds", body.Root)
	cue:Wait(move.Startup - 4)
	loud()
	floor = Hands.feet(body)
	Look.sound("DropLands", body.Root)
	lift(floor, radius)
	Look.ring(floor, 1.5, radius * 1.15, 0.36, { High = 3.4, Count = 44 })
	Fx.ring(Fx.down(floor + Vector3.new(0, 0.4, 0)), radius * 2.1, 0.26, Look.Paper)
	Fx.crack(floor, 9)
	Fx.dust(floor, 9)
	if isNear then
		Fx.flash(Look.Pink, 0.35, 0.12)
	end
end

local function dropHits(cue: Cue)
	if cue.Victim then
		Look.column(Hands.feet(cue.Victim), Look.Pink, 0.4)
	end
end

return { TheDrop = drop, TheDropHit = dropHits }
