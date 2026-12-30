--!strict
--[[
	Card: the card he has drawn, stuck in the lanyard so that everybody can read it. The server writes its name on the model as
	the attribute "Card"; the player who is him also walks as fast as it says.
]]

local Bodies = require("../../Bodies")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Paced = require("@game/ReplicatedStorage/Shared/Core/Paced")
local Sign = require("./Sign")

export type Print = { Word: string, Color: Color3, Ink: Color3, Name: string }

local WALK = Config.Feel.Walk
local UNDRAWN = "PLAYER" -- until he draws, the pass every tournament hangs round a neck
local EBONY, IVORY = Color3.fromRGB(30, 22, 44), Color3.fromRGB(250, 243, 228)

-- What is printed on each: one word that says what it does.
local PRINTS: { [string]: Print } = {
	Entrance = { Word = "FAST", Color = Color3.fromRGB(98, 208, 196), Ink = EBONY, Name = "" },
	Volume = { Word = "LOUD", Color = Color3.fromRGB(226, 84, 128), Ink = IVORY, Name = "" },
	Encore = { Word = "AGAIN", Color = Color3.fromRGB(150, 116, 232), Ink = IVORY, Name = "" },
	ThickSkin = { Word = "TOUGH", Color = Color3.fromRGB(255, 160, 74), Ink = EBONY, Name = "" },
	Comeback = { Word = "BACK", Color = Color3.fromRGB(140, 214, 106), Ink = EBONY, Name = "" },
}

local speeds: { [string]: number } = {}
for _, card in (Characters.get("Niemann").Passive.Params :: any).Cards do
	speeds[card.Id] = card.Speed or 1
	PRINTS[card.Id].Name = card.Name
end

local Card = {}

function Card.print(id: any): Print?
	return PRINTS[id]
end

-- Only the player's own body: everybody else's feet are moved by somebody else.
local function pace(model: Model, id: any)
	for _, body in Bodies.all() do
		if body.Model == model and body.IsLocal then
			local plain = Characters.get(body.Character.Id)
			body.Character = Paced.of(plain, speeds[id] or 1, WALK.Speed, WALK.SprintSpeed)
		end
	end
end

-- Keeps the card in the lanyard and the player's speed as the attribute says.
function Card.keep(model: Model, holder: BasePart, maid: ClientTypes.Maid)
	local word = Sign.write(holder, "", IVORY, { Fill = UDim2.fromScale(0.9, 0.62), At = UDim2.fromScale(0.5, 0.62) })
	Sign.write(holder, "WILD CARD", IVORY, { Fill = UDim2.fromScale(0.86, 0.22), At = UDim2.fromScale(0.5, 0.17) })
	local function show()
		local id = model:GetAttribute("Card")
		local print = PRINTS[id :: any]
		holder.Color = if print then print.Color else EBONY
		word.Text = if print then print.Word else UNDRAWN
		word.TextColor3 = if print then print.Ink else IVORY
		pace(model, id)
	end
	maid:Connect(model:GetAttributeChangedSignal("Card"), show)
	show()
	-- The body may join the list of bodies only after it is dressed.
	task.defer(show)
end

return Card
