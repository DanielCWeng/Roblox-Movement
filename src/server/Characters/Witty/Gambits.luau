--!strict
--[[
	Gambits: the knights he gives away. Alien Gambit: thrown like a paper plane, it jumps where he aims, looks at them, and goes
	off. Pressed again, or with R, he rides it there. Martian Gambit: the beam and a second knight meet in the middle.
]]

local Aiming = require("./Aiming")
local Beam = require("./Beam")
local Blasts = require("./Blasts")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Moves = require("../../Fight/Moves")
local Push = require("../../Body/Push")
local Summons = require("./Summons")

type Cast = FightTypes.Cast
type Fighter = FightTypes.Fighter

local KNIGHT_STARTS = Vector3.new(-1.2, 1, -2) -- from his hand
local HOP = { Distance = 7, Height = 3 } -- clear of the blast

local BACK_BONUS: number = (Characters.move("Witty", "AlienGambit").Params :: any).BackBonus

local Gambits = {}

local function ride(cast: Cast, blast: Blasts.Blast)
	cast:Turn("RideTheKnight")
	local fighter, move = cast.Fighter, cast.Move
	local params = cast.Params
	cast:Startup()
	local feet = Fighters.feet(fighter).Position
	local way = Vector3.new(blast.At.X - feet.X, 0, blast.At.Z - feet.Z)
	local look, distance = Aiming.flat(way, cast:Here().LookVector), way.Magnitude
	-- The arc that lasts exactly as long as the ride does.
	local seconds = move.Active / 60
	local height = workspace.Gravity * seconds * seconds / 8
	blast.Due = Fighters.time(fighter) + (move.Active + params.FuseFrames) / 60
	cast:Show("RideTheKnightGo", {
		At = CFrame.new(blast.At),
		Frames = move.Active,
		Fuse = params.FuseFrames,
	})
	Push.launch(fighter, look, { Distance = distance, Height = height }, 0)
	cast:Wait(move.Active)
	Push.launch(fighter, -look, HOP, 0)
	cast:Recover()
end

function Gambits.alien(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast:Say("AlienGambit")
	cast:Startup()
	local at = Aiming.spot(cast, params.Range)
	local blast = Blasts.after(cast, at, cast.Move.Hit :: any, params.FlightFrames + params.FuseFrames)
	cast:Show("AlienGambitJump", {
		From = cast:Here() * CFrame.new(KNIGHT_STARTS),
		At = CFrame.new(at),
		Frames = params.FlightFrames,
		Fuse = params.FuseFrames,
	})
	Summons.sacrifice(fighter)
	local last = (cast.Move.Again :: any).To
	while cast:Frame() <= last do
		if cast:Again() then
			ride(cast, blast)
			return
		end
		cast:Wait(1)
	end
	cast:Finish()
end

-- R while he aims: the same knight, and he sits on it from the start.
function Gambits.rideOff(cast: Cast)
	local gambit = Characters.move("Witty", "AlienGambit")
	local params = gambit.Params :: any
	cast:Say("AlienGambit")
	cast:Startup()
	local at = Aiming.spot(cast, params.Range)
	local blast = Blasts.after(cast, at, gambit.Hit :: any, params.FlightFrames + params.FuseFrames)
	blast.MoveId = "AlienGambit"
	Summons.sacrifice(cast.Fighter)
	ride(cast, blast)
end

-- Five more from behind; for the kit's BeforeHit.
function Gambits.sharpen(blow: FightTypes.Blow)
	if blow.MoveId == "AlienGambit" and blow.FromBehind and Summons.connected(blow.Outcome) then
		blow.Damage += BACK_BONUS
		blow.Hit.Badge = "Brilliant"
	end
end

local function isReady(fighter: Fighter, moveId: string): boolean
	return Cooldowns.isReady(fighter.Cooldowns, moveId, Fighters.time(fighter))
end

function Gambits.martian(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	cast.Target = Beam.remembered(fighter) or cast.Target
	if not isReady(fighter, "AlienGambit") then
		cast:Become("TractorBeam") -- no knight to give: the first idea goes on
		return
	end
	Moves.cooldown(fighter, "AlienGambit", Characters.move("Witty", "AlienGambit").Cooldown :: number)
	cast:Say("MartianGambit")
	local spot = Beam.mark(cast)
	local here = Fighters.feet(fighter).Position
	local look = Aiming.flat(spot - here, cast:Here().LookVector)
	local distance = Vector3.new(spot.X - here.X, 0, spot.Z - here.Z).Magnitude
	local caught = Beam.catch(cast, spot, params.Hold)
	local meet = spot
	if caught then
		local short = math.clamp(distance * params.MeetShare, math.min(distance, params.MeetLeast), distance)
		meet = Aiming.floor(here + look * short, here.Y)
		Beam.pull(cast, caught, distance - short, params.MeetFrames - 2)
	end
	cast:Show("MartianGambitCross", {
		From = cast:Here() * CFrame.new(KNIGHT_STARTS),
		Spot = CFrame.new(spot),
		At = CFrame.new(meet),
		Frames = params.MeetFrames,
	})
	Blasts.after(cast, meet, cast.Move.Hit :: any, params.MeetFrames)
	Summons.sacrifice(fighter)
	cast:Recover()
end

return Gambits
