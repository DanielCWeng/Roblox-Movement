--!strict
--[[
	Paced: a character that walks and sprints faster or slower than its data say, everything else as it is. The server (movement
	check, feet of dummies) and the player's own client (Movement) both ask the character how fast somebody may be.
]]

local Paced = {}

local made: { [any]: { [number]: any } } = setmetatable({}, { __mode = "k" }) :: any

-- share: 1.1 is a tenth faster. walk, sprint: the ordinary speeds, for characters that name none. The same copy every time.
function Paced.of<T>(character: T, share: number, walk: number, sprint: number): T
	if share == 1 then
		return character
	end
	local copies = made[character] or {}
	made[character] = copies
	if not copies[share] then
		local copy = table.clone(character :: any)
		copy.Walk = (copy.Walk or walk) * share
		copy.Sprint = (copy.Sprint or sprint) * share
		copies[share] = copy
	end
	return copies[share]
end

return Paced
