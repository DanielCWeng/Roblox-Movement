--!strict
-- Herd: every move that sends animals along a line: The Cow, Stampede, Two Knights, Four Knights, and the headbutt from the saddle.

local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Runs = require("./Runs")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local Herd = {}

local function countRides(fighter: Fighter)
	return function(_victim: Fighter, outcome: string)
		if outcome == "Hit" then
			Events.Deed:Fire(fighter, "ComingThrough", 1)
		end
	end
end

local function lineOf(cast: Cast, behind: number): CFrame
	local feet, look = Fighters.feet(cast.Fighter).Position, cast:Here().LookVector
	local from = feet - look * behind
	return CFrame.lookAt(from, from + look)
end

local function charge(cast: Cast, look: string, stops: boolean)
	local params, hits = cast.Params, cast.Move.Hits :: any
	Runs.start(cast.Fighter, cast, {
		From = lineOf(cast, params.Behind),
		Length = params.Length + params.Behind,
		Speed = params.Speed,
		Half = params.Half,
		Look = look,
		Contact = hits[1],
		Throw = hits[2],
		Ahead = params.Ahead,
		WallReach = params.WallReach,
		Tall = params.Height,
		Stops = stops,
		Each = countRides(cast.Fighter),
	})
end

function Herd.theCow(cast: Cast)
	cast:Startup()
	charge(cast, "Cow", true)
	cast:Say("TheCow")
	cast:Recover()
end

function Herd.stampede(cast: Cast)
	cast:Say("Stampede")
	cast:Startup()
	charge(cast, "Herd", false)
	cast:Recover()
end

function Herd.headbutt(cast: Cast)
	local from = cast:Here().Position
	cast:Startup()
	cast:Sweep(cast.Move.Active, nil, from)
	cast:Recover()
end

------------------------------------------------------------------------------------------------
-- Knights: out to their squares, and back
------------------------------------------------------------------------------------------------

local WAYS = { TwoKnights = { 90, -90 }, FourKnights = { 0, 90, 180, -90 } }

function Herd.knights(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	local hits = cast.Move.Hits :: any
	cast:Startup()
	local middle = lineOf(cast, 0)
	local out = params.OutFrames + params.StandFrames
	local met = {}
	local length = params.Side - params.Beside
	for index, degrees in WAYS[cast.MoveId :: "TwoKnights"] do
		local side = middle * CFrame.Angles(0, math.rad(degrees), 0)
		local from = (side * CFrame.new(0, 0, -params.Side)).Position
		Runs.start(fighter, cast, {
			From = CFrame.lookAt(from, middle.Position),
			Length = length,
			Speed = length / params.BackFrames * 60,
			Half = params.Half,
			Look = `Knight{index}`,
			Contact = if hits then hits[1] else cast.Move.Hit :: any,
			Throw = if hits then hits[2] else nil,
			Rest = if hits then nil else (cast.Move.Hit :: any).Stun - params.BackFrames,
			Ahead = 1.5,
			Jump = true,
			Tall = 1.2, -- any jump clears a knight that runs with its head down
			Met = met,
			Wait = out,
		})
	end
	cast:Show("Knights", {
		At = middle,
		Side = params.Side,
		Out = params.OutFrames,
		Stand = params.StandFrames,
		Back = params.BackFrames,
	})
	cast:Say(cast.MoveId)
	cast:Recover()
end

return Herd
