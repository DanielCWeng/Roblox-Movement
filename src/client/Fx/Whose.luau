--!strict
--[[
	Whose: for whom is what is being drawn just now, the player's own fight or somebody else's? Other people's fights are
	drawn quieter (Pool, Quality). Nobody passes it on by hand: whoever starts an effect or goes on with one (Cues, Timeline)
	runs it in here, and everything it draws meanwhile belongs to it.
]]

local Whose = {}

local quiet = false

function Whose.isQuiet(): boolean
	return quiet
end

-- For one that can't wait. Returns what it was before, to be put back afterwards.
function Whose.set(isQuiet: boolean): boolean
	local before = quiet
	quiet = isQuiet
	return before
end

-- For a function, or a thread that has been waiting. It may wait: whoever wakes it up again says anew whose it is.
function Whose.run(isQuiet: boolean, what: any, ...: any)
	local before = Whose.set(isQuiet)
	task.spawn(what, ...)
	quiet = before
end

return Whose
