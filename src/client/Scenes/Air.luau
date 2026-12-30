--!strict
--[[
	Air: what hangs and flies around the figures of a scene: dust, embers, lifted floor, rings of pressure. Owner: SCENES.
	Everything here is computed from the time of the shot, so it stands still in an impact frame and slows down with it.
	Places are in the scene's coordinates. For effects that run by themselves use Fx, with stage:Once.
]]

local Build = require("../Model/Build")
local ClientTypes = require("../ClientTypes")
local Paper = require("../Fx/Paper")
local Pool = require("../Fx/Pool")
local Quality = require("../Fx/Quality")

type Stage = ClientTypes.Stage

local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local DUST = Color3.fromRGB(196, 178, 150)

local Air = {}

local function amount(count: number): number
	return math.max(1, math.ceil(count * Quality.limits().Detail))
end

local function take(stage: Stage, kind: Pool.Kind, color: Color3, material: Enum.Material): BasePart
	local part = Pool.take(kind, Vector3.one * 0.1, Pool.Away, { Color = color, Material = material })
	stage.Maid:Add(function()
		Pool.give(part)
	end)
	return part
end

local function out(t: number): number
	return 1 - (1 - math.clamp(t, 0, 1)) ^ 3
end

export type MoteOptions = {
	Count: number?,
	Color: Color3?,
	Size: number?, -- studs, of the largest
	Wind: Vector3?, -- studs a second
	Glow: boolean?, -- embers and sparks; otherwise dust in the light
	At: number?, -- not before this time of the shot
}

-- Squares of dust or embers that drift through a box around `middle`, all through the shot.
function Air.motes(stage: Stage, middle: Vector3, box: Vector3, options: MoteOptions?)
	if not stage.Close then
		return
	end
	local o: MoteOptions = options or {}
	local random = Random.new(11)
	local wind, size = o.Wind or Vector3.new(0.6, 0.5, 0.2), o.Size or 0.12
	local motes: { { Part: BasePart, At: Vector3, Speed: number, Size: number, Phase: number } } = {}
	for i = 1, amount(o.Count or 36) do
		motes[i] = {
			Part = take(stage, "Block", o.Color or DUST, if o.Glow then NEON else SMOOTH),
			At = Vector3.new(random:NextNumber(), random:NextNumber(), random:NextNumber()),
			Speed = random:NextNumber(0.5, 1.6),
			Size = size * random:NextNumber(0.35, 1),
			Phase = random:NextNumber(0, 6),
		}
	end
	stage:Each(function(t)
		for _, mote in motes do
			if t < (o.At or 0) then
				mote.Part.CFrame = Pool.Away
				continue
			end
			local moved = wind * mote.Speed * t
			local x = (mote.At.X + moved.X / box.X) % 1
			local y = (mote.At.Y + moved.Y / box.Y) % 1
			local z = (mote.At.Z + moved.Z / box.Z) % 1
			local sway = Vector3.new(math.sin(t * 2.2 + mote.Phase), math.cos(t * 1.7 + mote.Phase), 0) * 0.25
			local at = middle + Vector3.new((x - 0.5) * box.X, (y - 0.5) * box.Y, (z - 0.5) * box.Z) + sway
			-- Small near the walls of the box, so that nothing jumps when it comes in on the other side.
			local edge = math.min(1, 8 * math.min(x, 1 - x), 8 * math.min(y, 1 - y), 8 * math.min(z, 1 - z))
			mote.Part.Size = Vector3.new(1, 1, 0.3) * math.max(0.02, mote.Size * edge)
			mote.Part.CFrame = stage.Origin * CFrame.new(at) * CFrame.Angles(t * mote.Speed * 2, mote.Phase + t, 0)
		end
	end)
end

export type BurstOptions =
	{ Count: number?, Size: number?, Color: Color3?, Seconds: number?, Up: number?, Way: Vector3? }

-- A cloud of square puffs that shoots out from a spot on the floor and hangs there. Way: it goes that way instead of round.
function Air.dust(stage: Stage, at: number, spot: Vector3, radius: number, options: BurstOptions?)
	local o: BurstOptions = options or {}
	local random = Random.new(math.floor(at * 100) + 5)
	local seconds = o.Seconds or 1.1
	local color = o.Color or DUST
	local puffs: { { Part: BasePart, Way: Vector3, Size: number, Turn: number } } = {}
	local count = amount(o.Count or 22)
	for i = 1, count do
		local around = (i + random:NextNumber(-0.4, 0.4)) / count * math.pi * 2
		local way = Vector3.new(math.cos(around), 0, math.sin(around)) * random:NextNumber(0.55, 1)
		if o.Way then
			way = o.Way.Unit * random:NextNumber(0.3, 1) + way * 0.35
		end
		puffs[i] = {
			Part = take(stage, "Block", color:Lerp(Color3.new(1, 1, 1), random:NextNumber(0, 0.25)), SMOOTH),
			Way = way * radius + Vector3.new(0, random:NextNumber(0.08, 0.4) * radius * (o.Up or 1), 0),
			Size = (o.Size or math.min(1.5, radius * 0.24)) * random:NextNumber(0.5, 1.2),
			Turn = random:NextNumber(0, 6),
		}
	end
	stage:Each(function(t)
		local u = (t - at) / seconds
		for _, puff in puffs do
			if u < 0 or u >= 1 then
				puff.Part.CFrame = Pool.Away
				continue
			end
			local gone = out(u * 1.25)
			puff.Part.Size = Vector3.one * puff.Size * (0.35 + 0.75 * gone)
			puff.Part.CFrame = stage.Origin
				* CFrame.new(spot + puff.Way * gone)
				* CFrame.Angles(puff.Turn + u, puff.Turn * 2 + u * 0.7, u)
			puff.Part.Transparency = 0.45 + 0.55 * u ^ 1.5
		end
	end)
end

export type BreakOptions = {
	Color: Color3?, -- default: that of the floor
	Material: Enum.Material?,
	Lift: number?, -- studs the loose pieces rise
	Hang: number?, -- seconds they hang before they fall
	Count: number?,
}

-- The floor gives way: slabs in a ring tilt up around the spot, loose pieces rise, hang and fall.
function Air.shatter(stage: Stage, at: number, spot: Vector3, radius: number, options: BreakOptions?)
	local o: BreakOptions = options or {}
	local random = Random.new(math.floor(at * 100) + 31)
	local _, ground = Paper.floor(stage.Origin * spot)
	local color = o.Color or (if ground then ground.Color else Color3.fromRGB(120, 100, 84))
	local material = o.Material or SMOOTH
	local slabs: { { Part: BasePart, At: CFrame, Tilt: number, Delay: number, Down: number } } = {}
	local pieces: { { Part: BasePart, From: Vector3, Way: Vector3, Up: number, Spin: Vector3 } } = {}
	for ring = 1, 2 do
		local count = amount(if ring == 1 then 9 else 13)
		for i = 1, count do
			local away = radius * (if ring == 1 then 0.5 else 0.95) * random:NextNumber(0.9, 1.12)
			local around = (i + ring * 0.5 + random:NextNumber(-0.2, 0.2)) / count * math.pi * 2
			local wide = 2 * math.pi * away / count * random:NextNumber(0.8, 1.05)
			local deep = radius * 0.42 * random:NextNumber(0.8, 1.2)
			local part = take(stage, "Block", Build.darker(color, random:NextNumber(0, 0.3)), material)
			part.Size = Vector3.new(wide, radius * 0.11, deep)
			table.insert(slabs, {
				Part = part,
				At = CFrame.new(spot) * CFrame.Angles(0, around, 0) * CFrame.new(0, 0, -away),
				Tilt = math.rad(random:NextNumber(16, 40) / ring ^ 0.5),
				Delay = ring * 0.03,
				Down = radius * 0.03,
			})
		end
	end
	for i = 1, amount(o.Count or 18) do
		local around = random:NextNumber(0, math.pi * 2)
		local size = radius * random:NextNumber(0.04, 0.15)
		local part = take(stage, "Block", Build.darker(color, random:NextNumber(0, 0.4)), material)
		part.Size = Vector3.new(size, size * random:NextNumber(0.5, 1), size * random:NextNumber(0.6, 1.4))
		pieces[i] = {
			Part = part,
			From = spot + Vector3.new(math.cos(around), 0, math.sin(around)) * radius * random:NextNumber(0.2, 0.9),
			Way = Vector3.new(math.cos(around), 0, math.sin(around)) * radius * random:NextNumber(0.1, 0.5),
			Up = (o.Lift or radius * 0.9) * random:NextNumber(0.35, 1.1),
			Spin = random:NextUnitVector() * random:NextNumber(1, 5),
		}
	end
	local hang = o.Hang or 0.25
	stage:Each(function(t)
		for _, slab in slabs do
			local u = (t - at - slab.Delay) / 0.12
			local risen = if u <= 0 then 0 else out(u) + 0.18 * math.sin(math.min(u, 3) * math.pi / 1.5) * math.exp(-u)
			slab.Part.CFrame = if u <= 0
				then Pool.Away
				else stage.Origin * slab.At * CFrame.Angles(-slab.Tilt * risen, 0, 0) * CFrame.new(
					0,
					slab.Down * risen,
					0
				)
		end
		for _, piece in pieces do
			local passed = t - at
			if passed <= 0 then
				piece.Part.CFrame = Pool.Away
				continue
			end
			local rise = out(passed / 0.35)
			local fall = math.max(0, passed - 0.35 - hang)
			local y = math.max(piece.Part.Size.Y / 2, piece.Up * rise - 60 * fall * fall)
			local spin = piece.Spin * math.min(passed, 0.35 + hang + 0.5)
			piece.Part.CFrame = stage.Origin
				* CFrame.new(piece.From + piece.Way * rise + Vector3.new(0, y, 0))
				* CFrame.Angles(spin.X, spin.Y, spin.Z)
		end
	end)
end

-- A ring of pressure that races outwards over the floor, or across `axis`: thin blocks, bright, gone in a moment.
function Air.shock(
	stage: Stage,
	at: number,
	spot: Vector3,
	radius: number,
	color: Color3,
	seconds: number?,
	axis: CFrame?
)
	local long, count = seconds or 0.35, amount(28)
	local bars = {}
	for i = 1, count do
		bars[i] = take(stage, "Block", color, NEON)
	end
	stage:Each(function(t)
		local u = (t - at) / long
		for i, bar in bars do
			if u < 0 or u >= 1 then
				bar.CFrame = Pool.Away
				continue
			end
			local away = radius * (0.12 + 0.88 * out(u))
			local thick = radius * 0.05 * (1 - u)
			bar.Size =
				Vector3.new(2 * math.pi * away / count * 1.06, math.max(0.02, thick * 0.5), math.max(0.02, thick * 2))
			bar.CFrame = stage.Origin
				* CFrame.new(spot)
				* (axis or CFrame.identity)
				* CFrame.Angles(0, i / count * math.pi * 2, 0)
				* CFrame.new(0, 0, -away)
			bar.Transparency = u ^ 2
		end
	end)
end

return Air
