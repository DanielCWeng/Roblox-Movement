--[[
	Is hammering on the buttons as good as knowing something? Three people without a sparring brain (tests/stress/Hands): one
	who mashes, one who knows a single combo, one who knows it and blocks. Each of them against the first partner in town, and
	against each other. Prints numbers, judges nothing. From the repo root:
	  lune run tests/stress/mashing [minutes against the partner] [fights for each pair] [characters, or all] [seed] [difficulty]
	With SET="Feel.M1.StringEndLockFrames=60 ..." in front it tries other numbers of shared/Config.
	The rival is always Gotham or, for him, Magnus, played by the same kind of hands.
]]

local process = require("@lune/process")
local roblox = require("@lune/roblox")

local FirstCombo = require("../../src/shared/Core/FirstCombo")
local Hands = require("./Hands")
local Roster = require("../Roster")
local Stage = require("../../tools/viewer/lib/Stage")
local Types = require("../../tools/viewer/lib/Types")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local MINUTES = tonumber(process.args[1]) or 3
local ROUNDS = tonumber(process.args[2]) or 6
local CHARACTERS = if process.args[3] and process.args[3] ~= "all"
	then string.split(process.args[3], ",")
	else Roster.Ids
local SEED = tonumber(process.args[4]) or 1
local DIFFICULTY = process.args[5] or "First"

local AT_ONCE, APART, FLOOR = 6, 70, 200
local THICK = 40 -- a downslam at 30 steps a second falls through a thin one in the stand-in for Roblox
local MOST_SECONDS = 150 -- a fight longer than this is a draw
local PAUSE = 1 -- seconds without a blow: the next one is a new opening
local PARTNER = "Fischer" -- who comes first in town
local KINDS = { "Masher", "One combo", "Combo and block" }

local set = { "Place.Empty=true" }
for change in string.gmatch(process.env.SET or "", "%S+") do
	table.insert(set, change)
end

local stage = Stage.new({ players = {}, serverFps = 30, set = set })
stage:advance(0.5)
local server = stage.server
local function get(name: string): any
	return assert(stage:module("server", name), name)
end
local function run(fn: () -> ())
	server.scheduler:spawn(fn)
end

local fighters, partners, events = get("Fight.Fighters"), get("Sparring.Partner"), get("Server.Events")
local sparring, state, cooldowns = get("Sparring.Sparring"), get("Core.FighterState"), get("Core.Cooldowns")
local moveClass = get("Core.MoveClass")
local random = Types.Random.new(SEED)
for _ = 1, SEED * 7 do
	server.random:NextNumber()
end

local driver = get("Sparring.Driver")
-- The habits of a character are for bodies with a brain: these here have hands of their own.
local opponentOf = driver.opponent
function driver.opponent(fighter: any): any?
	return if fighter.Memory.HasHands then nil else opponentOf(fighter)
end

local game = {
	Driver = driver,
	Random = random,
	Now = function()
		return stage:now()
	end,
	IsReady = function(fighter: any, step: string): boolean
		return cooldowns.isReady(fighter.Cooldowns, step, fighters.time(fighter))
	end,
	CanBeHit = function(fighter: any): boolean
		local now = fighters.time(fighter)
		return not (
			state.isRagdolled(fighter.State, now)
			or state.isGettingUp(fighter.State, now)
			or state.isInvulnerable(fighter.State, now)
		)
	end,
}

run(function()
	local floor = server.globals.Instance.new("Part")
	floor.Anchored = true
	floor.Size = Vector3.new(900, THICK, 900)
	floor.Position = Vector3.new(0, FLOOR - THICK / 2, 0)
	floor.Parent = server.globals.workspace
	for _, fighter in table.clone(fighters.all()) do
		sparring.removePartner(fighter)
	end
end)

-- What their attacks were worth: "M1" and "Skill" apart.
type Tally = { [string]: { Thrown: number, Landed: number, Damage: number } }
type Side = {
	Kind: string, -- one of KINDS, or "Partner"
	Character: string,
	Fighter: any,
	Hands: any?,
	Partner: any?,
	Dealt: number,
	Lost: number, -- health
	Won: number,
	Finished: number, -- combos, by hands that have been put away
	By: Tally,
	Openings: number, -- times it got its first blow in
	LastBlowAt: number,
	FirstAt: number?, -- the first K.O., in seconds
	FallenAt: number?,
}
type Match = { Name: string, Spot: number, Sides: { Side }, Seconds: number, Began: number, UntilOneFalls: boolean }

local matches: { [number]: Match } = {}
local waiting: { () -> Match } = {}
local finished: { Match } = {}

local function middleOf(spot: number): any
	return Vector3.new(((spot - 1) % 3 - 1) * APART * 2, FLOOR, (math.floor((spot - 1) / 3) - 0.5) * APART * 2)
end

local function cornerOf(spot: number, index: number): any
	local middle = middleOf(spot)
	return CFrame.lookAt(middle + Vector3.new(0, 0, if index == 1 then 12 else -12), middle)
end

local function enter(match: Match, index: number)
	local side, other = match.Sides[index], match.Sides[3 - index]
	local at = cornerOf(match.Spot, index)
	local fighter = fighters.spawn({ Character = side.Character, At = at, Arena = `Bench{match.Spot}` })
	side.Fighter, side.FallenAt = fighter, nil
	local function rival(): any?
		local one = other.Fighter
		return if one and not one.State.dead then one else nil
	end
	if side.Hands then
		side.Finished += side.Hands.Finished
	end
	fighter.Memory.HasHands = side.Kind ~= "Partner"
	if side.Kind == "Partner" then
		side.Partner = partners.new(fighter, DIFFICULTY, at)
	elseif side.Kind == "Masher" then
		side.Hands = Hands.masher(game, fighter, rival)
	else
		side.Hands = Hands.combo(game, fighter, rival, side.Kind == "Combo and block")
	end
end

local function sideOf(fighter: any): (Side?, Side?, Match?)
	for _, match in matches do
		for i, side in match.Sides do
			if side.Fighter == fighter then
				return side, match.Sides[3 - i], match
			end
		end
	end
	return nil, nil, nil
end

events.Hurt:Connect(function(victim, amount, _source, by)
	local side, other = sideOf(victim)
	if side and other then
		side.Lost += amount
		if by == other.Fighter then
			other.Dealt += amount
		end
	end
end)
events.MoveStarted:Connect(function(cast)
	local side = sideOf(cast.Fighter)
	if side then
		side.By[moveClass.of(cast.MoveId)].Thrown += 1
	end
end)
local counted: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any
events.HitLanded:Connect(function(blow)
	local side = sideOf(blow.Attacker)
	if side and blow.Outcome == "Hit" then
		local by = side.By[moveClass.of(blow.MoveId)]
		by.Damage += blow.Damage or 0
		if stage:now() - side.LastBlowAt > PAUSE then
			side.Openings += 1
		end
		side.LastBlowAt = stage:now()
		local cast = blow.Cast
		if cast and not counted[cast] then
			counted[cast] = true
			by.Landed += 1
		end
	end
	if side and side.Hands then
		side.Hands.Landed(blow.MoveId, blow.Outcome)
	end
end)
events.KnockedOut:Connect(function(victim)
	local side, other, match = sideOf(victim)
	if side and other and match and not side.FallenAt then
		side.FallenAt = stage:now()
		other.Won += 1
		other.FirstAt = other.FirstAt or stage:now() - match.Began
	end
end)

local function tally(): Tally
	return {
		M1 = { Thrown = 0, Landed = 0, Damage = 0 },
		Skill = { Thrown = 0, Landed = 0, Damage = 0 },
	}
end

local function side(kind: string, character: string): Side
	return {
		Kind = kind,
		Character = character,
		Fighter = nil,
		Dealt = 0,
		Lost = 0,
		Won = 0,
		Finished = 0,
		By = tally(),
		Openings = 0,
		LastBlowAt = -math.huge,
	}
end

local function plan(name: string, a: Side, b: Side, seconds: number, untilOneFalls: boolean)
	table.insert(waiting, function()
		return { Name = name, Spot = 0, Sides = { a, b }, Seconds = seconds, Began = 0, UntilOneFalls = untilOneFalls }
	end)
end

for _, id in CHARACTERS do
	for _, kind in KINDS do
		if MINUTES > 0 then
			plan(
				`{kind} - partner`,
				side(kind, id),
				side("Partner", if id == PARTNER then "Magnus" else PARTNER),
				MINUTES * 60,
				false
			)
		end
	end
	for _ = 1, ROUNDS do
		local rival = if id == "Gotham" then "Magnus" else "Gotham"
		plan("One combo - Masher", side("One combo", id), side("Masher", rival), MOST_SECONDS, true)
		plan("One combo - Masher", side("One combo", rival), side("Masher", id), MOST_SECONDS, true)
		plan("Combo and block - Masher", side("Combo and block", id), side("Masher", rival), MOST_SECONDS, true)
	end
end

run(function()
	server:service("RunService").Heartbeat:Connect(function(dt)
		for _, match in matches do
			for i, one in match.Sides do
				if one.Partner and not one.Fighter.State.dead then
					local other = match.Sides[3 - i].Fighter
					one.Partner.Manner.Rival = if other and not other.State.dead then other else one.Fighter
					partners.step(one.Partner, dt)
				elseif one.Hands then
					one.Hands.Step()
				end
			end
		end
	end)
end)

local function step(match: Match): boolean
	local now = stage:now()
	local over = now - match.Began >= match.Seconds
	for i, one in match.Sides do
		if one.FallenAt and now - one.FallenAt > 3 then
			if match.UntilOneFalls then
				over = true
			else
				run(function()
					fighters.remove(one.Fighter)
					enter(match, i)
				end)
			end
		end
	end
	return over
end

local began = os.clock()
while #waiting > 0 or next(matches) do
	for spot = 1, AT_ONCE do
		if not matches[spot] and #waiting > 0 then
			local match = table.remove(waiting, 1)()
			match.Spot, match.Began = spot, stage:now()
			run(function()
				matches[spot] = match
				enter(match, 1)
				enter(match, 2)
			end)
		end
	end
	stage:advance(1 / 30)
	for spot, match in table.clone(matches) :: any do
		if step(match) then
			matches[spot] = nil
			table.insert(finished, match)
			run(function()
				for _, one in match.Sides do
					one.Finished += if one.Hands then one.Hands.Finished else 0
					fighters.remove(one.Fighter)
				end
			end)
		end
	end
end

------------------------------------------------------------------------------------------------
-- What came of it
------------------------------------------------------------------------------------------------

type Sum = {
	Matches: number,
	Won: number,
	Lost: number,
	Dealt: number,
	Taken: number,
	Seconds: number,
	First: { number },
	Finished: number,
	By: { [string]: Tally }, -- kind of hands
	Openings: { [string]: number },
}
local sums: { [string]: Sum } = {}
local names: { string } = {}
local function add(name: string, match: Match)
	local sum = sums[name]
	if not sum then
		sum = {
			Matches = 0,
			Won = 0,
			Lost = 0,
			Dealt = 0,
			Taken = 0,
			Seconds = 0,
			First = {},
			Finished = 0,
			By = {},
			Openings = {},
		}
		sums[name] = sum
		table.insert(names, name)
	end
	local a, b = match.Sides[1], match.Sides[2]
	local until_ = match.Seconds
	if match.UntilOneFalls then
		until_ = a.FirstAt or b.FirstAt or match.Seconds
	end
	sum.Matches += 1
	sum.Won += a.Won
	sum.Lost += b.Won
	sum.Dealt += a.Dealt
	sum.Taken += b.Dealt
	sum.Seconds += until_
	sum.Finished += a.Finished
	for _, one in match.Sides do
		local whole = sum.By[one.Kind] or tally()
		sum.By[one.Kind] = whole
		sum.Openings[one.Kind] = (sum.Openings[one.Kind] or 0) + one.Openings
		for class, by in one.By do
			whole[class].Thrown += by.Thrown
			whole[class].Landed += by.Landed
			whole[class].Damage += by.Damage
		end
	end
	if a.FirstAt then
		table.insert(sum.First, a.FirstAt)
	end
end
for _, match in finished do
	add(match.Name, match)
	if #CHARACTERS > 1 then
		add(`   {match.Sides[1].Character}/{match.Sides[2].Character}: {match.Name}`, match)
	end
end
print(string.format("seed %d, partner %s, %s", SEED, DIFFICULTY, table.concat(CHARACTERS, " ")))
for _, id in CHARACTERS do
	print(`  {id}: {table.concat(FirstCombo.of(Roster.All[id]), " ")}`)
end
table.sort(names)
print(
	string.format(
		"%-46s %5s %5s %5s %9s %9s %8s %8s",
		"",
		"runs",
		"won",
		"lost",
		"dealt/min",
		"taken/min",
		"1st K.O.",
		"combos"
	)
)
for _, name in names do
	local sum = sums[name]
	table.sort(sum.First)
	print(
		string.format(
			"%-46s %5d %5d %5d %9.0f %9.0f %7.0fs %8d",
			name,
			sum.Matches,
			sum.Won,
			sum.Lost,
			sum.Dealt / sum.Seconds * 60,
			sum.Taken / sum.Seconds * 60,
			sum.First[math.ceil(#sum.First / 2)] or -1,
			sum.Finished
		)
	)
	if string.sub(name, 1, 1) ~= " " then
		for kind, by in sum.By do
			local openings = sum.Openings[kind]
			print(
				string.format(
					"      %-16s got in %4.1f times a minute, %4.1f damage each time",
					kind,
					openings / sum.Seconds * 60,
					(by.M1.Damage + by.Skill.Damage) / math.max(1, openings)
				)
			)
			for class, one in by do
				print(
					string.format(
						"      %-16s %-5s thrown %5d, landed %3.0f%%, %4.0f damage a minute, %4.1f for each",
						kind,
						class,
						one.Thrown,
						one.Landed / math.max(1, one.Thrown) * 100,
						one.Damage / sum.Seconds * 60,
						one.Damage / math.max(1, one.Thrown)
					)
				)
			end
		end
	end
end
for _, entry in server.logs do
	if entry.level == "error" then
		print("ERROR " .. string.match(entry.text, "^[^\n]+"))
	end
end
print(string.format("%.0f s of computing", os.clock() - began))
