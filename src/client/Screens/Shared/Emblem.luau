--!strict
-- Emblem: a character's own piece on its own dark colour: name plates, lists, cards.

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Make = require("../Kit/Make")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")
local Theme = require("../Kit/Theme")

-- size: of the square; the piece in it is the next smaller multiple of twelve. nil if nobody is called that.
return function(character: string?, size: number, props: { [string]: any }): Frame?
	if not character or not Characters.has(character) then
		return nil
	end
	local colors = Theme.character(Characters.get(character))
	props.Name = props.Name or "Emblem"
	props.Size = UDim2.fromOffset(size, size)
	props.BackgroundColor3 = colors.Ink
	local inlay = Make("Frame", props)
	Sign(Signs.emblem(character), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = math.max(12, math.floor((size - 6) / 12) * 12),
		Parent = inlay,
	}, { Paper = colors.Main, Main = "Ivory" })
	return inlay
end
