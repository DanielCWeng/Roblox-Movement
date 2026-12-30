--!strict
--[[
	Hands: who may answer a prompt on the map that only matters to the player who uses it. Owner: MAP.
	A prompt of such a kind is only offered once somebody has said they would answer it:
		Hands.on("Bust", function(part) ... part:GetAttribute("Character") ... end)
		Hands.on("Bay", function(part) ... part:GetAttribute("Bay") ... end)
]]

local Hands = {
	Changed = nil :: (() -> ())?, -- set by PromptSystem
}

local answers: { [string]: (BasePart) -> () } = {}

-- One answer per kind: a later one takes the place of an earlier one.
function Hands.on(kind: string, answer: (BasePart) -> ())
	answers[kind] = answer
	if Hands.Changed then
		Hands.Changed()
	end
end

function Hands.answer(kind: string): ((BasePart) -> ())?
	return answers[kind]
end

return Hands
