--!strict
--[[
	CardBag: cards that come up in a mixed order, every one of them once before any comes back. Pure module, for Wild Card's
	passive. Variety and not luck: whoever has seen four of the five knows the next one.
]]

export type Bag = { Ids: { string }, Left: { string }, Last: string? }

local CardBag = {}

function CardBag.new(ids: { string }): Bag
	return { Ids = table.clone(ids), Left = {}, Last = nil }
end

-- pick(n): a whole number from 1 to n.
function CardBag.draw(bag: Bag, pick: (number) -> number): string
	local isNewRound = #bag.Left == 0
	if isNewRound then
		bag.Left = table.clone(bag.Ids)
	end
	local index = pick(#bag.Left)
	-- The last card of one round and the first of the next are never the same.
	if isNewRound and #bag.Left > 1 and bag.Left[index] == bag.Last then
		index = index % #bag.Left + 1
	end
	local id = table.remove(bag.Left, index) :: string
	bag.Last = id
	return id
end

return CardBag
