--!strict
--[[
	Decks: everything the little sister does with sound. Three waves straight ahead; the bass, that lifts whoever stands near
	her on the floor; and together with her sister four rings that run outwards, one on every beat.
]]

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Hitbox = require("../../Fight/Hitbox")
local Jumps = require("./Jumps")
local Rhythm = require("./Rhythm")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast
type Ring = {
	Cast: Cast,
	Params: any,
	Hit: any,
	At: Vector3,
	Arena: string,
	Starts: number,
	Passed: { [Fighter]: boolean },
}

local HALF_BODY = 1.5 -- studs: a ring touches somebody before it is under the middle of them
local SAME_FLOOR = 7

local Decks = {}

function Decks.soundCheck(cast: Cast)
	local params, passed = cast.Params, 0
	cast:Startup()
	for _, hit in cast.Move.Hits :: any do
		cast:Wait((hit.At or 0) - passed)
		passed = hit.At or 0
		cast:Shoot({
			From = cast:Muzzle(),
			Speed = params.Speed,
			Range = params.Range,
			Radius = params.Radius,
			Hit = hit,
			Look = "SoundWave",
		})
	end
	cast:Recover()
end

function Decks.theDrop(cast: Cast)
	local hit = cast.Move.Hit :: any
	cast:Say("TheDrop")
	cast:Startup()
	local at = cast:Here()
	for _, victim in Hitbox.find(cast.Fighter, hit.Shape, at) do
		Jumps.ask(cast, victim, hit, at.Position)
	end
	for _, thing in Hitbox.things(cast.Fighter, hit.Shape, at) do
		thing.Struck(cast.Fighter, hit.Damage, at.Position)
	end
	cast:Recover()
end

function Decks.remix(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Startup()
	Rhythm.start(fighter) -- the first ring is count one
	local every = (fighter.Character.Passive.Params :: any).BeatSeconds
	local rings, feet = fighter.Memory.Rings or {}, Fighters.feet(fighter)
	fighter.Memory.Rings = rings
	for i = 1, params.Rings do
		table.insert(
			rings,
			{
				Cast = cast,
				Params = params,
				Hit = cast.Move.Hit,
				At = feet.Position,
				Arena = fighter.Arena,
				Starts = Fighters.time(fighter) + (i - 1) * every,
				Passed = {},
			} :: Ring
		)
	end
	cast:Show("RemixRings", { At = feet, Every = every })
	cast:Recover()
end

local function roll(fighter: Fighter, ring: Ring, radius: number)
	for _, victim in Fighters.near(ring.Arena, ring.At, ring.Params.To + SAME_FLOOR) do
		local way = victim.Root.Position - ring.At
		local off = math.abs(Vector3.new(way.X, 0, way.Z).Magnitude - radius)
		if
			not ring.Passed[victim]
			and off <= ring.Params.Thick / 2 + HALF_BODY
			and math.abs(way.Y) <= SAME_FLOOR
			and Fighters.canHurt(fighter, victim)
		then
			ring.Passed[victim] = true
			Jumps.ask(ring.Cast, victim, ring.Hit, ring.At)
		end
	end
end

function Decks.step(fighter: Fighter)
	local rings: { Ring }? = fighter.Memory.Rings
	local now = Fighters.time(fighter)
	for i = if rings then #rings else 0, 1, -1 do
		local ring = (rings :: { Ring })[i]
		local params = ring.Params
		local u = (now - ring.Starts) * 60 / params.Frames
		if u > 1 or ring.Arena ~= fighter.Arena then
			table.remove(rings :: { Ring }, i)
		elseif u >= 0 then
			roll(fighter, ring, params.From + (params.To - params.From) * u)
		end
	end
	Jumps.step(fighter)
end

return Decks
