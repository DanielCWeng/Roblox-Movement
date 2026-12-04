--!strict
--[[
	CutsceneRules: the rules every combat cutscene must follow (docs/mvp.md section 6).
	  - Shorter than MaxSeconds (4s).
	  - Every participant is locked and invulnerable for the whole cutscene.
	Pure module.
]]

local CutsceneRules = {}

export type Shot = { Name: string, Seconds: number }
export type Definition = {
	Id: string,
	Shots: { Shot },
	Letterbox: boolean,
	LockParticipants: boolean,
}

function CutsceneRules.duration(def: Definition): number
	local total = 0
	for _, shot in def.Shots do
		total += shot.Seconds
	end
	return total
end

-- Returns ok, reason.
function CutsceneRules.validate(def: Definition, maxSeconds: number): (boolean, string?)
	if #def.Shots == 0 then
		return false, def.Id .. " has no shots"
	end
	for _, shot in def.Shots do
		if shot.Seconds <= 0 then
			return false, def.Id .. ": shot " .. shot.Name .. " has no length"
		end
	end
	local d = CutsceneRules.duration(def)
	if d >= maxSeconds then
		return false, string.format("%s lasts %.2fs; cutscenes must be under %.2fs", def.Id, d, maxSeconds)
	end
	return true, nil
end

-- When does each shot start (seconds from cutscene start)?
function CutsceneRules.shotStarts(def: Definition): { [string]: number }
	local starts = {}
	local t = 0
	for _, shot in def.Shots do
		starts[shot.Name] = t
		t += shot.Seconds
	end
	return starts
end

-- The lock window for participants: the whole cutscene.
function CutsceneRules.lockWindow(def: Definition, start: number): (number, number)
	return start, start + CutsceneRules.duration(def)
end

return CutsceneRules
