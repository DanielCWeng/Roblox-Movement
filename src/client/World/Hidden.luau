--!strict
--[[
	Hidden: parts of the map that this player doesn't see just now. Owner: MAP. There may be several reasons at once (far
	away, just broken), and a part is back only when none is left.
]]

local Hidden = {}

local reasons: { [BasePart]: { [string]: true } } = setmetatable({}, { __mode = "k" }) :: any

function Hidden.set(part: BasePart, why: string, on: boolean)
	local own = reasons[part]
	if on then
		if not own then
			own = {}
			reasons[part] = own
		end
		own[why] = true
		part.LocalTransparencyModifier = 1
	elseif own and own[why] then
		own[why] = nil
		if next(own) == nil then
			reasons[part] = nil
			part.LocalTransparencyModifier = 0
		end
	end
end

return Hidden
