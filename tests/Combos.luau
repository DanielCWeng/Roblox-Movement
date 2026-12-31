--[[
	Combos: walks through the routes of shared/Combos frame by frame, for the specs and scripts/kit_tables.
]]

local Config = require("../src/shared/Config")
local Roster = require("./Roster")
local Routes = require("../src/shared/Combos")

local Combos = {}

type Route = Routes.Route

Combos.Routes = Routes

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
	local change = move.Params and (move.Params.QuickStartup or move.Params.ChangeFrames)
	if change then
		return { Startup = nil, Frames = change, Damage = 0, CutsIn = move.Params.CutsInto ~= nil }
	end
	local free = move.Startup + move.Active + move.Recovery
	if move.Chain and next then
		local into = if string.match(next, "^P%d$") then "M1" else "Skill"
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
			-- Another piece, another sister: between two hits, or into the one that has just landed.
			extra += now.Frames
			if now.CutsIn and before then
				before.Free = math.min(before.Free, before.LastHit + 1)
			end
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
		local text: any = if string.match(step, "^P%d$") then "M1" else Roster.All[id].Moves[step].Name
		table.insert(list, if type(text) == "string" then text else text.Parody)
	end
	return table.concat(list, " > ")
end

Combos.Cap = Config.Fight.Combo.DamageCap

return Combos
