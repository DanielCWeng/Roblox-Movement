--!strict
-- The Cow, the headbutt, the moo and the start of the knights. What runs along a line is in Runs.

local ClientTypes = require("../../../ClientTypes")
local Company = require("../Company")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local WHISTLES = 6 -- frames until the fingers are in the mouth
local RUN_UP = 6 -- studs farther back than where the charge begins: she is already running there
local NOTES = 3

------------------------------------------------------------------------------------------------
-- The Cow: a whistle, and she goes and gets her run-up. Where she will come along lies on the floor meanwhile
------------------------------------------------------------------------------------------------

local function note(at: Vector3, way: Vector3, delay: number)
	local head = Pool.take("Ball", Vector3.one * 0.05, Pool.Away, { Color = Look.Milk, Material = Enum.Material.Neon })
	local stem = Pool.take("Block", Vector3.one * 0.05, Pool.Away, { Color = Look.Milk, Material = Enum.Material.Neon })
	Timeline.add(0.5, function(t)
		local size = math.min(1, t * 5) * (1 - math.max(0, t - 0.6) / 0.4)
		local place = at + way * (1 + 3 * Look.out(t)) + Vector3.new(0, 1.2 * t + 0.25 * math.sin(t * 12), 0)
		head.Size = Vector3.one * math.max(0.02, 0.36 * size)
		head.CFrame = CFrame.new(place)
		stem.Size = Vector3.new(0.08, math.max(0.02, 0.7 * size), 0.08)
		stem.CFrame = CFrame.new(place + Vector3.new(0.14, 0.35 * size, 0))
	end, function()
		Pool.give(head)
		Pool.give(stem)
	end, delay)
end

local function theCow(cue: Cue)
	local body, move = cue.Body, cue.Move
	local params: any = if move then move.Params else {}
	local startup = if move then move.Startup else 24
	local own, isMine, back = Company.lend(body)
	cue.Maid:Add(function()
		-- If she has started by then, it is the run that has her, and this does nothing.
		back()
	end)
	if own then
		local from = own.At
		local last = 0
		Hands.draw(body, startup + 4, function(frame, t)
			if not isMine() then
				return
			end
			-- In a bow round her friend, so that nobody sees her walk through anybody.
			local root = body.Root.CFrame
			local feet = Hands.feet(body)
			local line = CFrame.lookAlong(feet, Look.flat(root.LookVector))
			local start = (line * CFrame.new(0, 0, (params.Behind or 11) + RUN_UP)).Position
			local bow = (line * CFrame.new(-7, 0, 8)).Position
			local u = Look.smooth(math.min(1, t * 1.15))
			local at = from.Position:Lerp(bow, u):Lerp(bow:Lerp(start, u), u)
			local way = at - own.At.Position
			local look = if u < 0.8 and way.Magnitude > 0.02 then Look.flat(way) else line.LookVector
			local turned = own.At.LookVector:Lerp(look, 0.3)
			Company.move(
				own,
				CFrame.lookAlong(Vector3.new(at.X, Look.floor(at).Y, at.Z), Look.flat(turned)),
				(frame - last) / 60,
				nil
			)
			last = frame
		end)
	end
	-- Her lane, for whoever looks down.
	local line = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector))
	local from = Look.floor(line.Position) + Vector3.new(0, 0.12, 0)
	cue.Maid:Add(Fx.arrow(from, from + line.LookVector * 22, (params.Half or 3) * 1.4, (startup + 8) / 60, Look.Sky))
	cue:Wait(WHISTLES)
	Look.sound("Whistle", body.Root)
	local head = Hands.limb(body, "Head")
	for i = 1, NOTES do
		note(
			head.Position,
			Look.flat(body.Root.CFrame.LookVector + body.Root.CFrame.RightVector * (i - 2) * 0.6),
			(i - 1) * 0.07
		)
	end
end

local function carried(cue: Cue)
	local victim = cue.Victim
	if victim then
		local own = Company.of(cue.Body)
		if own then
			own.Load = victim
		end
		local at = victim.Root.Position
		Fx.star(at, 4, Look.Milk)
		Fx.squares(CFrame.new(at) * CFrame.Angles(math.pi / 2, 0, 0), 8, 20, Look.Spot)
	end
end

------------------------------------------------------------------------------------------------
-- Headbutt
------------------------------------------------------------------------------------------------

local function headbutt(cue: Cue)
	local body = cue.Body
	local function hooves(): Vector3
		return Look.floor((body.Root.CFrame * CFrame.new(0.7, 0, -1.6)).Position)
	end
	Look.sound("Snort", body.Root)
	for _ = 1, 2 do
		cue:Wait(6)
		-- She paws the ground. It has never meant anything good.
		Look.turf(hooves(), -body.Root.CFrame.LookVector, 4)
		Fx.dust(hooves(), 1.8)
	end
	local own = Company.of(body)
	if own then
		Look.snort(own.Cow.Joint("Head").CFrame * CFrame.new(0, -0.3, -1.7))
	end
	cue:Wait(8)
	Look.sound("Gallop", body.Root)
	Fx.dust(hooves(), 5)
	Fx.afterimage(body, Look.Sky, 0.25)
	if cue.Mine then
		Fx.speedLines(0.5, 0.25)
	end
	for _ = 1, 3 do
		cue:Wait(4)
		Look.turf(hooves(), -body.Root.CFrame.LookVector, 4)
	end
end

local function butted(cue: Cue)
	local victim = cue.Victim
	if victim then
		local at = victim.Root.Position + Vector3.new(0, 0.5, 0)
		local way = Look.flat(at - cue.Body.Root.Position)
		Fx.star(at, 7, Look.Milk)
		Fx.ring(CFrame.lookAlong(at, way), 9, 0.26, Look.Brass)
		Fx.ring(CFrame.lookAlong(at + way * 1.5, way), 13, 0.34, Look.Milk)
		Fx.debris(Look.floor(at), 6, 22)
	end
end

------------------------------------------------------------------------------------------------
-- Moo
------------------------------------------------------------------------------------------------

local function moo(cue: Cue)
	local body = cue.Body
	if not Company.isUp(body.Model) then
		Company.act(body, "Moo")
	end
	-- She breathes in: it comes together before it goes out.
	local floor = Look.floor(Hands.feet(body)) + Vector3.new(0, 0.3, 0)
	Look.sound("BreathIn", body.Root)
	local ring = Pool.take("Cylinder", Vector3.one * 0.05, Pool.Away, { Color = Look.Milk, Transparency = 0.6 })
	cue.Maid:Add(function()
		Pool.give(ring)
	end)
	Hands.draw(body, 14, function(_, t)
		local wide = 16 * (1 - Look.out(t)) + 1
		ring.Size = Vector3.new(0.12, wide, wide)
		ring.Transparency = 0.85 - 0.35 * t
		ring.CFrame = CFrame.new(floor) * CFrame.Angles(0, 0, math.pi / 2)
	end, function()
		ring.CFrame = Pool.Away
	end)
end

-- The server says when it is out, and how far it goes. Two rings: what is heard, and what comes after.
local function mooRing(cue: Cue)
	local floor = Look.floor((cue.Data.At :: CFrame).Position) + Vector3.new(0, 0.1, 0)
	local radius: number = cue.Data.Radius
	Look.moo(floor, radius, 0.42, 3.2)
	Look.moo(floor, radius * 0.72, 0.4, 1.8, 0.09)
	Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), radius * 2, 0.3, Look.Milk)
	Fx.dust(floor, radius * 0.7)
	Look.sound("Moo", cue.Body.Root, { Pitch = 1.25 - radius * 0.02 })
end

------------------------------------------------------------------------------------------------
-- The knights: small ones, out of her hands
------------------------------------------------------------------------------------------------

local function calls(cue: Cue)
	local body, move = cue.Body, cue.Move
	Look.sound("KnightsCall", body.Root)
	cue:Wait(if move then move.Startup - 1 else 13)
	for _, side in { "Left", "Right" } do
		Fx.star(Hands.at(body, side), 2.4, if side == "Left" then Look.Sky else Look.Pink)
	end
end

return {
	TheCow = theCow,
	TheCowHit = carried,
	Headbutt = headbutt,
	HeadbuttHit = butted,
	Moo = moo,
	MooRing = mooRing,
	TwoKnights = calls,
	TwoKnightsHit = carried,
	FourKnights = calls,
	FourKnightsHit = carried,
	StampedeHit = carried,
}
