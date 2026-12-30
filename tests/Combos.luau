--[[
	Combos: routes that must always work, as listed in docs/v3/characters. A test walks through each one frame by frame,
	and scripts/kit_tables writes them into the pages. "P1" to "P4" are punches of the M1 string.
	Travel: frames a move needs to arrive, when it covers ground before it hits.
]]

local Config = require("../src/shared/Config")
local Roster = require("./Roster")

local Combos = {}

export type Route = { Name: string, Steps: { string }, Travel: { [string]: number }?, Note: string }

Combos.Routes = {
	Gotham = {
		{
			Name = "First one to learn",
			Steps = { "P1", "P2", "P3", "KnightFork", "P4" },
			Note = "The fork keeps your count, so the fourth punch is still there. Hold jump for the uppercut.",
		},
		{
			Name = "The donation",
			Steps = { "KnightFork", "P1", "P2", "P3", "TheRook" },
			Note = "The rook can't be blocked and can't be escaped.",
		},
		{
			Name = "Awakened",
			Steps = { "ThePin", "P1", "P2", "P3", "DiscoveredAttack" },
			Note = "Pinned, they can't dash out between the punches.",
		},
	},
	Witty = {
		{
			Name = "Come here",
			Steps = { "TractorBeam", "P1", "P2", "P3", "P4" },
			Note = "The only sure way from far away into a string.",
		},
		{
			Name = "Come back",
			Steps = { "P1", "P2", "P3", "TractorBeam", "P1", "P2", "P3", "P4" },
			Note = "The beam starts your count again. Close to the fifty-point rule when you are nearly down yourself.",
		},
	},
	Magnus = {
		{
			Name = "Small advantages",
			Steps = { "Squeeze", "P1", "P2", "P3", "TableSlam" },
			Note = "Ten threats on the way: their next skill slips.",
		},
		{
			Name = "Off the board",
			Steps = { "P1", "P2", "P3", "Trade" },
			Note = "Less damage, but the skill they needed is gone for five seconds.",
		},
	},
	Hikaru = {
		{
			Name = "Blitz",
			Steps = { "Increment", "P1", "P2", "P3", "BulletBrawl" },
			Note = "And two seconds back on the clock.",
		},
		{
			Name = "Into the crowd",
			Steps = { "P1", "P2", "P3", "KingToss" },
			Note = "Aim the camera at their friends.",
		},
	},
	Fischer = {
		{ Name = "Correct", Steps = { "BestByTest", "P1", "P2", "P3", "LongDiagonal" }, Note = "Bishop all the way." },
		{
			Name = "Change of piece",
			Steps = { "BestByTest", "P1", "P2", "P3", "SwapPiece", "CrushTheMind" },
			Note = "The swap takes two frames right after a hit. The hammer needs every one that is left.",
		},
	},
	Niemann = {
		{
			Name = "Through the boards",
			Steps = { "FoldingBoards", "GrandEntrance" },
			Travel = { GrandEntrance = 12 },
			Note = "Boards at 20 studs, then kick through them: 27 in all with the bonus.",
		},
		{
			Name = "Long distance",
			Steps = { "FlickedPawn", "GrandEntrance" },
			Travel = { GrandEntrance = 14 },
			Note = "Only when the pawn hits from more than 12 studs.",
		},
		{
			Name = "Say it",
			Steps = { "P1", "P2", "P3", "SpeaksForItself" },
			Note = "Then walk away. The bonus is for not attacking.",
		},
	},
} :: { [string]: { Route } }

local function punch(character, index: number)
	local hit = Roster.string(character)[index]
	return {
		Startup = hit.Startup,
		Free = hit.Startup + hit.Active + hit.Recovery,
		LastHit = hit.Startup,
		Stun = hit.Stun,
		Damage = hit.Damage,
	}
end

-- When a step first hits, when it last hits, how long that stuns and when its owner may act again.
local function describe(character, step: string, next: string?)
	if string.match(step, "^P%d$") then
		return punch(character, tonumber(string.sub(step, 2)) :: number)
	end
	local move = character.Moves[step]
	if step == "SwapPiece" then
		return { Startup = nil, Frames = move.Params.QuickStartup, Damage = 0 }
	end
	local free = move.Startup + move.Active + move.Recovery
	if move.Chain and next then
		local into = if string.match(next, "^P") then "M1" else "Skill"
		if table.find(move.Chain.Into, into) then
			free = math.min(free, move.Chain.From)
		end
	end
	local lastHit, stun = move.Startup, 0
	if move.Hits then
		local last = move.Hits[#move.Hits]
		lastHit += last.At or 0
		stun = last.Stun or 0
	elseif move.Hit then
		lastHit += if move.Every then move.Every * (math.floor(move.Active / move.Every) - 1) else 0
		stun = move.Hit.Stun or 0
	end
	return { Startup = move.Startup, Free = free, LastHit = lastHit, Stun = stun, Damage = Roster.damage(move) }
end

-- Walks the route. Returns the damage and the tightest gap in frames; below 0 it isn't a combo.
function Combos.walk(id: string, route: Route): (number, number)
	local character = Roster.All[id]
	local damage, tightest, extra = 0, math.huge, 0
	local before = nil
	for i, step in route.Steps do
		local now = describe(character, step, route.Steps[i + 1])
		damage += now.Damage
		if not now.Startup then
			extra += now.Frames -- a swap between two hits
			continue
		end
		if before then
			local travel = route.Travel and route.Travel[step] or 0
			local arrives = before.Free + extra + now.Startup + travel
			tightest = math.min(tightest, before.LastHit + before.Stun - arrives)
		end
		before, extra = now, 0
	end
	return damage, tightest
end

function Combos.names(id: string, route: Route): string
	local list = {}
	for _, step in route.Steps do
		local text: any = if string.match(step, "^P") then "M1" else Roster.All[id].Moves[step].Name
		table.insert(list, if type(text) == "string" then text else text.Parody)
	end
	return table.concat(list, " > ")
end

Combos.Cap = Config.Fight.Combo.DamageCap

return Combos
