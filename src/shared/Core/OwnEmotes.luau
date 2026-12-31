--!strict
--[[
	OwnEmotes: a character's own emotes are free but for the last ones on their list: those come with K.O.s as that
	character. Pure module.
]]

local OwnEmotes = {}

-- K.O.s the emote at `index` of `count` asks for. locks: what the last ones ask for, in their order.
function OwnEmotes.knockouts(index: number, count: number, locks: { number }): number
	return locks[index - (count - #locks)] or 0
end

-- The wheel as it is shown: squares nobody has put anything on hold the character's own emotes, in their order.
function OwnEmotes.fill(wheel: { string }, own: { string }, slots: number): { string }
	local shown, nextOne = {}, 1
	for slot = 1, slots do
		local id = wheel[slot] or ""
		while id == "" and own[nextOne] do
			if not table.find(wheel, own[nextOne]) then
				id = own[nextOne]
			end
			nextOne += 1
		end
		shown[slot] = id
	end
	return shown
end

return OwnEmotes
