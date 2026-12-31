--!strict
-- Numbers: how a number of health or damage is written. There is one place in the game where none of them is true (Tal's forest).

local WrongNumbers = require("@game/ReplicatedStorage/Shared/Core/WrongNumbers")

local Numbers = {}

local wrongUntil = 0 -- on os.clock

-- From now on they are wrong, for so long. Whoever wants that says it again and again.
function Numbers.confuse(seconds: number)
	wrongUntil = os.clock() + seconds
end

function Numbers.areWrong(): boolean
	return os.clock() < wrongUntil
end

function Numbers.write(number: number): string
	if Numbers.areWrong() then
		return WrongNumbers.of(number, os.clock()) .. WrongNumbers.Mark
	end
	return tostring(number)
end

return Numbers
