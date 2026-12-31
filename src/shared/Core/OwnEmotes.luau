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

return OwnEmotes
