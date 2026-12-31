--!strict
--[[
	Shuffle: the back row in another order. An order says for each of the four buttons which skill lies on it now:
	{ 3, 1, 4, 2 }: button 1 has the third skill. Without an order every skill is on its own button.
	The slots of a fighter never change because of it; only Core/Buttons looks through it. Pure module.
]]

local Shuffle = {}

local BUTTONS = 4

-- A new order in which no skill stays where it was. random gives 0 to 1.
function Shuffle.order(random: () -> number): { number }
	local order: { number } = {}
	local isDone = false
	while not isDone do
		for i = 1, BUTTONS do
			order[i] = i
		end
		for i = BUTTONS, 2, -1 do
			local j = 1 + math.min(i - 1, math.floor(random() * i))
			order[i], order[j] = order[j], order[i]
		end
		isDone = true
		for button, skill in order do
			isDone = isDone and button ~= skill
		end
	end
	return order
end

-- Which skill lies on this button.
function Shuffle.skillOn(order: { number }?, button: number): number
	return if order then order[button] or button else button
end

-- Which button this skill lies on.
function Shuffle.buttonOf(order: { number }?, skill: number): number
	return if order then table.find(order, skill) or skill else skill
end

return Shuffle
