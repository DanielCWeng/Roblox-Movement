--!nonstrict
--[[
	ComboWalk: do these moves follow each other without a gap? Counts frames as the server does. A step is a punch of the
	string ("P1" to "P4") or a move id. Used by Core/FirstCombo, and by the tests for every route in shared/Combos.
	Pure module.
]]

local Punches = require("./Punches")
local Types = require("../Types")

export type Step = {
	Startup: number?, -- nil: a quick change between two hits, over after Frames
	Free: number?, -- frames until its owner may do the next thing
	LastHit: number?,
	Stun: number?, -- of the last hit
	Frames: number?,
	CutsIn: boolean?,
}

local ComboWalk = {}

function ComboWalk.isPunch(step: string): boolean
	return string.match(step, "^P%d$") ~= nil
end

-- The move behind a step.
function ComboWalk.move(character: Types.Character, step: string): Types.Move
	local index = string.match(step, "^P(%d)$")
	return if index then Punches.of(character)[`M1_{index}`] else character.Moves[step]
end

-- The button for a step: "M1", "Skill1" to "Skill4" or "Special", whichever of the character's kits it is in.
function ComboWalk.button(character: any, step: string): string?
	if ComboWalk.isPunch(step) then
		return "M1"
	elseif step == character.Special or step == character.Awakening.Special then
		return "Special"
	end
	local all = { character.Slots, character.Awakening.Slots }
	for _, style in character.Styles or {} do
		table.insert(all, style.Slots)
	end
	for _, slots in all do
		local at = table.find(slots, step)
		if at then
			return `Skill{at}`
		end
	end
	return nil
end

local function describe(character: any, step: string, next: string?): Step
	local move: any = ComboWalk.move(character, step)
	local change = move.Params and (move.Params.QuickStartup or move.Params.ChangeFrames)
	if change then
		return { Frames = change, CutsIn = move.Params.CutsInto ~= nil }
	end
	local free = move.Startup + move.Active + move.Recovery
	if move.Chain and next then
		local into = if ComboWalk.isPunch(next) then "M1" else "Skill"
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
	return { Startup = move.Startup, Free = free, LastHit = lastHit, Stun = stun }
end

--[[
	The tightest gap of a route in frames: how much longer the stun lasts than the next blow needs. Below 0 it is no combo.
	travel: frames a move needs to arrive, when it covers ground before it hits.
]]
function ComboWalk.spare(character: Types.Character, steps: { string }, travel: { [string]: number }?): number
	local tightest, extra = math.huge, 0
	local before: any = nil
	for i, step in steps do
		local now = describe(character, step, steps[i + 1])
		if not now.Startup then
			-- Another piece, another sister: between two hits, or into the one that has just landed.
			extra += now.Frames
			if now.CutsIn and before then
				before.Free = math.min(before.Free, before.LastHit + 1)
			end
			continue
		end
		if before then
			local arrives = before.Free + extra + now.Startup + ((travel and travel[step]) or 0)
			tightest = math.min(tightest, before.LastHit + before.Stun - arrives)
		end
		before, extra = now, 0
	end
	return tightest
end

return ComboWalk
