--[[
	Every character against every character, played by the sparring brain on the real server code: who wins, how long it
	takes, what does the damage, the longest combos, and whether anybody ever hangs. Prints numbers, judges nothing.
	From the repo root:
	  lune run tests/stress/fights [fights for each pairing] [seed] [characters, e.g. Gotham,Magnus] [difficulty] [meter]
	With characters given, only pairings in which one of them takes part; Gotham+Magnus: only this pairing. meter: the share of a full meter everybody
	starts with, 0 to 1; the brain rarely lives long enough to awaken from nothing.
	The brain plays every character by the same few rules and combines little, so its win rates say which kit is easy to
	win with, not which one is strongest in good hands.
]]

local process = require("@lune/process")
local roblox = require("@lune/roblox")

local Stage = require("../../tools/viewer/lib/Stage")
local Types = require("../../tools/viewer/lib/Types")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local ROUNDS = tonumber(process.args[1]) or 4
local SEED = tonumber(process.args[2]) or 1
local ONLY = process.args[3] and process.args[3] ~= "all" and string.split(process.args[3], ",") or nil
local DIFFICULTY = process.args[4] or "Hard"
local METER = tonumber(process.args[5]) or 0
local CHARACTERS = { "Gotham", "Hikaru", "Magnus", "Witty", "Fischer", "Niemann", "Polgar", "Pigeon" }

local AT_ONCE = 6 -- fights side by side, each in an arena of its own
local APART = 60 -- studs between two of them: rays only meet the map, but keep them off each other all the same
local MOST_SECONDS = 180 -- a fight longer than this counts as a draw
local HELPLESS_SECONDS = 7 -- out of action for so long outside a scene: something has hung
local CAST_SECONDS = 12
local QUIET_SECONDS = 20 -- nobody hits anybody for so long: is one of them stuck?
local FLOOR = 200 -- a slab high over the town: its ground has stairs and drawers to fall into
local STRAYED = 50 -- studs from the middle of their arena: put back into it
local FREE_FRAMES = 6 -- able to act for so long ends a combo

local stage = Stage.new({ players = {}, serverFps = 30, set = { "Place.Empty=true" } })
stage:advance(0.5)
local server = stage.server
local function get(name: string): any
	return assert(stage:module("server", name), name)
end
local function run(fn: () -> ())
	server.scheduler:spawn(fn)
end

local fighters, scenes = get("Fight.Fighters"), get("Fight.Scenes")
local sparring, partners, events = get("Sparring.Sparring"), get("Sparring.Partner"), get("Server.Events")
local config, state = get("Shared.Config"), get("Core.FighterState")

local random = Types.Random.new(SEED)
for _ = 1, SEED * 7 do
	server.random:NextNumber() -- the brains roll their dice with it: another seed is another evening
end
run(function()
	local floor = server.globals.Instance.new("Part")
	floor.Anchored = true
	floor.Size = Vector3.new(500, 4, 500)
	floor.Position = Vector3.new(0, FLOOR - 2, 0)
	floor.Parent = server.globals.workspace
end)
run(function()
	for _, fighter in table.clone(fighters.all()) do
		sparring.removePartner(fighter)
	end
end)

type Side = {
	Id: string,
	Fighter: any,
	Partner: any, -- server/Sparring/Partner: the brain and its hands
	Dealt: number,
	Combo: { Damage: number, From: number, Moves: { string } }?,
	FreeSince: number?,
	HelplessSince: number?,
	CastSince: number?,
	LastCast: any,
	Awakened: boolean,
}
type Fight = { Spot: number, Sides: { Side }, Began: number, Winner: number?, EndedAt: number?, LastBlow: number }

local wins: { [string]: { [string]: { Won: number, Lost: number, Drawn: number } } } = {}
local lengths: { number } = {}
local sources: { [string]: { [string]: { Damage: number, Used: number, Hit: number } } } = {}
local combos: { { Text: string, Damage: number, Seconds: number } } = {}
local odd: { string } = {}
local totals: { [string]: { Fights: number, Won: number, Seconds: number, Awakened: number, Domains: number, Left: number } } =
	{}
for _, id in CHARACTERS do
	wins[id], sources[id] = {}, {}
	totals[id] = { Fights = 0, Won = 0, Seconds = 0, Awakened = 0, Domains = 0, Left = 0 }
	for _, other in CHARACTERS do
		wins[id][other] = { Won = 0, Lost = 0, Drawn = 0 }
	end
end

local waiting: { { string } } = {}
for _ = 1, ROUNDS do
	for i, a in CHARACTERS do
		for j = i + 1, #CHARACTERS do
			local b = CHARACTERS[j]
			if
				not ONLY
				or table.find(ONLY, a)
				or table.find(ONLY, b)
				or table.find(ONLY, `{a}+{b}`)
				or table.find(ONLY, `{b}+{a}`)
			then
				table.insert(waiting, if random:NextNumber() < 0.5 then { a, b } else { b, a })
			end
		end
	end
end
local total = #waiting

-- Same words in a row, counted.
local function short(words: { string }): string
	local list, count = {}, 0
	for i, word in words do
		count += 1
		if words[i + 1] ~= word then
			table.insert(list, if count == 1 then word else `{word} x{count}`)
			count = 0
		end
	end
	return table.concat(list, " ")
end

local fights: { [number]: Fight } = {}

local function sideOf(fighter: any): (Side?, Side?, Fight?)
	for _, fight in fights do
		for i, side in fight.Sides do
			if side.Fighter == fighter then
				return side, fight.Sides[3 - i], fight
			end
		end
	end
	return nil, nil, nil
end

local function sourceOf(id: string, move: string): any
	local base = string.match(move, "^[^:]+") or move
	base = if string.sub(base, 1, 3) == "M1_" then "M1" else base
	sources[id][base] = sources[id][base] or { Damage = 0, Used = 0, Hit = 0 }
	return sources[id][base]
end

events.Hurt:Connect(function(victim, amount, source, by)
	local side, other, fight = sideOf(victim)
	if not side or not other or not fight then
		return
	end
	fight.LastBlow = stage:now()
	if by == other.Fighter then
		sourceOf(other.Id, source).Damage += amount
		other.Dealt += amount
	else
		sourceOf(side.Id, `(self) {source}`).Damage += amount
	end
	local combo = side.Combo
	if combo then
		combo.Damage += amount
		table.insert(combo.Moves, source)
	end
end)
events.MoveStarted:Connect(function(cast)
	local side = sideOf(cast.Fighter)
	if side then
		sourceOf(side.Id, cast.MoveId).Used += 1
	end
end)
events.HitLanded:Connect(function(blow)
	local side = sideOf(blow.Attacker)
	if side and (blow.Outcome == "Hit" or blow.Outcome == "GuardBreak") then
		sourceOf(side.Id, blow.MoveId).Hit += 1
	end
end)
events.Awakened:Connect(function(fighter)
	local side = sideOf(fighter)
	if side then
		side.Awakened = true
	end
end)
events.DomainOpened:Connect(function(domain)
	local side = sideOf(domain.Owner)
	if side then
		totals[side.Id].Domains += 1
	end
end)
events.KnockedOut:Connect(function(victim)
	local side, other, fight = sideOf(victim)
	if side and other and fight and not fight.Winner then
		fight.Winner = table.find(fight.Sides, other)
		fight.EndedAt = stage:now()
		local left = other.Fighter.State.hp / other.Fighter.State.maxHp
		totals[other.Id].Left += left
		totals[side.Id].Left -= left
	end
end)

local function middleOf(spot: number): any
	return Vector3.new(((spot - 1) % 3 - 1) * APART * 2, FLOOR, (math.floor((spot - 1) / 3) - 0.5) * APART * 2)
end

local function cornerOf(spot: number, index: number): any
	local middle = middleOf(spot)
	return CFrame.lookAt(middle + Vector3.new(0, 0, if index == 1 then 9 else -9), middle)
end

local function begin(spot: number, pair: { string })
	local function add(index: number): Side
		local at = cornerOf(spot, index)
		local fighter = fighters.spawn({ Character = pair[index], At = at, Arena = `Bench{spot}` })
		fighter.Eval.value = config.Fight.Eval.Max * METER
		if fighter.Character.Meter == "Score" then
			fighter.Score = math.floor(fighter.Character.Passive.Params.PointsToAwaken * METER)
		end
		return {
			Id = pair[index],
			Fighter = fighter,
			Partner = partners.new(fighter, DIFFICULTY, at),
			Dealt = 0,
			Combo = nil,
			FreeSince = nil,
			HelplessSince = nil,
			CastSince = nil,
			LastCast = nil,
			Awakened = false,
		}
	end
	run(function()
		local a, b = add(1), add(2)
		a.Partner.Manner.Rival, b.Partner.Manner.Rival = b.Fighter, a.Fighter
		fights[spot] =
			{ Spot = spot, Sides = { a, b }, Began = stage:now(), Winner = nil, EndedAt = nil, LastBlow = stage:now() }
	end)
end

local function note(fight: Fight, text: string)
	local a, b = fight.Sides[1], fight.Sides[2]
	table.insert(odd, string.format("%s - %s at %.1f s: %s", a.Id, b.Id, stage:now() - fight.Began, text))
end

local function endCombo(side: Side, other: Side)
	local combo = side.Combo
	side.Combo = nil
	if combo and combo.Damage > 0 then
		table.insert(combos, {
			Text = `{other.Id} on {side.Id}: {short(combo.Moves)}`,
			Damage = combo.Damage,
			Seconds = (side.FreeSince or stage:now()) - combo.From,
		})
	end
end

local function keepInside(fight: Fight)
	local strayed = false
	for _, side in fight.Sides do
		local fighter = side.Fighter
		if fighter.Arena ~= `Bench{fight.Spot}` or fighter.State.dead or scenes.isLocked(fighter) then
			return
		end
		strayed = strayed or (fighter.Root.Position - middleOf(fight.Spot)).Magnitude > STRAYED
	end
	if strayed then
		run(function()
			for i, side in fight.Sides do
				fighters.place(side.Fighter, cornerOf(fight.Spot, i))
			end
		end)
	end
end

local function describe(side: Side): string
	local fighter, brain = side.Fighter, side.Partner.Brain
	local at = fighter.Root.Position
	return string.format(
		"%s (%.0f %.0f %.0f), %s, %s, hidden %s, sees somebody %s, can act %s, holds %s, safe %s, arena %s",
		side.Id,
		at.X,
		at.Y,
		at.Z,
		brain.phase,
		if fighter.Cast then fighter.Cast.MoveId else "no move",
		tostring(fighter.Model:GetAttribute("Hidden") == true),
		tostring(side.Partner.Target ~= nil),
		tostring((state.canAct(fighter.State, fighters.time(fighter)))),
		if next(fighter.Held) then tostring(next(fighter.Held)) else "nothing",
		tostring(fighter.Safe),
		fighter.Arena
	)
end

local function look(fight: Fight)
	local now = stage:now()
	keepInside(fight)
	if now - fight.LastBlow > QUIET_SECONDS then
		note(fight, `quiet for {QUIET_SECONDS} s: {describe(fight.Sides[1])}; {describe(fight.Sides[2])}`)
		fight.LastBlow = now
	end
	for i, side in fight.Sides do
		local fighter, other = side.Fighter, fight.Sides[3 - i]
		if fighter.State.dead then
			endCombo(side, other)
			continue
		end
		local free = (state.canAct(fighter.State, fighters.time(fighter)))
		local inScene = scenes.isLocked(fighter)
		if free then
			side.HelplessSince = nil
			side.FreeSince = side.FreeSince or now
			if now - side.FreeSince :: number >= FREE_FRAMES / 60 then
				endCombo(side, other)
			end
		else
			side.FreeSince = nil
			side.Combo = side.Combo or { Damage = 0, From = now, Moves = {} }
			side.HelplessSince = if inScene then nil else side.HelplessSince or now
			if side.HelplessSince and now - side.HelplessSince > HELPLESS_SECONDS then
				note(fight, `{side.Id} has been helpless for {HELPLESS_SECONDS} s ({fighter.State.stunKind})`)
				side.HelplessSince = math.huge
			end
		end
		if fighter.Cast ~= side.LastCast then
			side.LastCast, side.CastSince = fighter.Cast, now
		elseif fighter.Cast and side.CastSince and now - side.CastSince > CAST_SECONDS and not inScene then
			note(fight, `{side.Id} has been doing {fighter.Cast.MoveId} for {CAST_SECONDS} s`)
			side.CastSince = nil
		end
	end
end

local function finish(fight: Fight)
	local a, b = fight.Sides[1], fight.Sides[2]
	local seconds = (fight.EndedAt or stage:now()) - fight.Began
	if fight.Winner then
		table.insert(lengths, seconds)
		local won, lost = fight.Sides[fight.Winner], fight.Sides[3 - fight.Winner]
		wins[won.Id][lost.Id].Won += 1
		wins[lost.Id][won.Id].Lost += 1
		totals[won.Id].Won += 1
	else
		wins[a.Id][b.Id].Drawn += 1
		wins[b.Id][a.Id].Drawn += 1
		local apart = (a.Fighter.Root.Position - b.Fighter.Root.Position).Magnitude
		note(
			fight,
			`nobody has won ({math.floor(a.Fighter.State.hp)} : {math.floor(b.Fighter.State.hp)}), {math.floor(apart)} studs apart`
		)
	end
	for _, side in fight.Sides do
		totals[side.Id].Fights += 1
		totals[side.Id].Seconds += seconds
		totals[side.Id].Awakened += if side.Awakened then 1 else 0
	end
	fights[fight.Spot] = nil
	run(function()
		fighters.remove(a.Fighter)
		fighters.remove(b.Fighter)
	end)
end

run(function()
	server:service("RunService").Heartbeat:Connect(function(dt)
		for _, fight in fights do
			for _, side in fight.Sides do
				partners.step(side.Partner, dt)
			end
		end
	end)
end)

local began, done = os.clock(), 0
while #waiting > 0 or next(fights) do
	for spot = 1, AT_ONCE do
		if not fights[spot] and #waiting > 0 then
			begin(spot, table.remove(waiting, 1) :: { string })
		end
	end
	stage:advance(1 / 30)
	for _, fight in table.clone(fights) :: any do
		look(fight)
		local now = stage:now()
		if (fight.EndedAt and now - fight.EndedAt > 2.5) or now - fight.Began > MOST_SECONDS then
			finish(fight)
			done += 1
			if done % 15 == 0 then
				print(string.format("... %d of %d fights, %.0f s", done, total, os.clock() - began))
			end
		end
	end
end
stage:advance(4)

------------------------------------------------------------------------------------------------
-- What it was like
------------------------------------------------------------------------------------------------

table.sort(lengths)
local function share(part: number): number
	return lengths[math.max(1, math.ceil(#lengths * part))] or 0
end
print(string.format("\n%d fights, %s, seed %d, meter %.2f", total, DIFFICULTY, SEED, METER))
print(
	string.format(
		"time to a K.O.: a tenth under %.0f s, half under %.0f s, nine tenths under %.0f s",
		share(0.1),
		share(0.5),
		share(0.9)
	)
)
print(
	"\nwon against (rows beat columns); then won in all, and how much health they had more at the end, in % of a life"
)
print(string.format("%-9s", "") .. table.concat(CHARACTERS, "  "))
for _, id in CHARACTERS do
	local cells = {}
	for _, other in CHARACTERS do
		local cell = wins[id][other]
		local count = cell.Won + cell.Lost + cell.Drawn
		table.insert(cells, string.format(`%-{#other}s`, if count == 0 then "-" else `{cell.Won}/{count}`))
	end
	local sum = totals[id]
	print(
		string.format("%-9s", id)
			.. table.concat(cells, "  ")
			.. string.format(
				"   %3.0f %%  %+3.0f  awakened %d, domains %d",
				100 * sum.Won / math.max(1, sum.Fights),
				100 * sum.Left / math.max(1, sum.Fights),
				sum.Awakened,
				sum.Domains
			)
	)
end
print("\nwhat did the damage (for each fight; uses, blows that landed)")
for _, id in CHARACTERS do
	local list = {}
	for move, numbers in sources[id] do
		table.insert(list, { Move = move, Numbers = numbers })
	end
	table.sort(list, function(x, y)
		return if x.Numbers.Damage == y.Numbers.Damage then x.Move < y.Move else x.Numbers.Damage > y.Numbers.Damage
	end)
	local words, fought = {}, math.max(1, totals[id].Fights)
	for _, entry in list do
		local n = entry.Numbers
		table.insert(
			words,
			string.format("%s %.1f (%.1f, %.1f)", entry.Move, n.Damage / fought, n.Used / fought, n.Hit / fought)
		)
	end
	print(`{id}: {table.concat(words, "; ")}`)
end
table.sort(combos, function(x, y)
	return x.Damage > y.Damage
end)
print("\nthe hardest combos")
for i = 1, math.min(12, #combos) do
	print(string.format("%5.1f damage in %4.1f s  %s", combos[i].Damage, combos[i].Seconds, combos[i].Text))
end
table.sort(combos, function(x, y)
	return x.Seconds > y.Seconds
end)
print("\nthe longest")
for i = 1, math.min(8, #combos) do
	print(string.format("%4.1f s, %5.1f damage  %s", combos[i].Seconds, combos[i].Damage, combos[i].Text))
end
print(`\nodd: {#odd}`)
for _, line in odd do
	print("  " .. line)
end
local left = 0
for _, fighter in fighters.all() do
	left += 1
	print(`  still there: {fighter.Name}, {fighter.Arena}`)
end
local seen: { [string]: number } = {}
for _, entry in server.logs do
	if entry.level == "error" or entry.level == "warn" then
		local text = string.match(entry.text, "^[^\n]+") or entry.text
		seen[text] = (seen[text] or 0) + 1
	end
end
print("script errors and warnings:")
for text, count in seen do
	print(`  {count} x {text}`)
end
print(string.format("%.0f s of computing", os.clock() - began))
assert(#combos > 0, "nobody has hit anybody: the partners don't fight each other")
