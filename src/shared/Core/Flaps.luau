--!strict
--[[
	Flaps: a line on a flap board that turns into another one, letter by letter from the left. The same share always shows the
	same letters.
]]

local LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
local EACH = 0.4 -- share of the time one letter keeps turning
local TURNS = 9 -- letters it shows before it stops

local Flaps = {}

function Flaps.text(from: string, to: string, share: number): string
	if share <= 0 then
		return from
	elseif share >= 1 then
		return to
	end
	local long = math.max(#from, #to)
	local text = table.create(long)
	for i = 1, long do
		local before = if i <= #from then from:sub(i, i) else " "
		local after = if i <= #to then to:sub(i, i) else " "
		local own = (share - (i - 1) / long * (1 - EACH)) / EACH
		if own <= 0 or before == after then
			text[i] = before
		elseif own >= 1 then
			text[i] = after
		else
			local which = (i * 7 + after:byte() * 3 + math.floor(own * TURNS) * 5) % #LETTERS + 1
			text[i] = LETTERS:sub(which, which)
		end
	end
	return table.concat(text)
end

return Flaps
