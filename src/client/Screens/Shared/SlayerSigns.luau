--!strict
--[[
	SlayerSigns: whoever plays a character that hits the healthier ones harder (Core/Slayer) sees over each of them how much:
	a small crown and "+12%". Nobody else sees it. It is there in a duel too, where names aren't.
]]

local Bodies = require("../../Bodies")
local ClientTypes = require("../../ClientTypes")
local Doubles = require("../../Scenes/Doubles")
local Look = require("../Kit/Look")
local Make = require("../Kit/Make")
local Now = require("./Now")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")
local Slayer = require("@game/ReplicatedStorage/Shared/Core/Slayer")
local Write = require("../Kit/Write")

type Body = ClientTypes.Body
type Mark = { Board: BillboardGui, Text: TextLabel, Shown: number }

local SlayerSigns = {}

local function make(body: Body, folder: Instance, factor: number): Mark
	local board = Make("BillboardGui", {
		Name = "Giant",
		Size = UDim2.fromOffset(74 * factor, 26 * factor),
		StudsOffsetWorldSpace = Vector3.new(0, 1.9, 0),
		SizeOffset = Vector2.new(0, 1.5), -- over the name and the health
		LightInfluence = 0,
		AlwaysOnTop = true,
		Adornee = body.Model:FindFirstChild("Head") or body.Root,
		Parent = folder,
	})
	local root = Make("Frame", {
		Size = UDim2.fromScale(1 / factor, 1 / factor),
		Parent = board,
	}, { Make("UIScale", { Scale = factor }) })
	Sign(
		Signs.button("Crown"),
		{ Position = UDim2.fromOffset(0, 1), Size = 24, Parent = root },
		{ Paper = "Brass", Main = "Brass" }
	)
	local text = Write.over(root, "", {
		TextSize = Look.Small,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(27, 0),
		Size = UDim2.new(1, -27, 1, 0),
	})
	return { Board = board, Text = text, Shown = -1 }
end

-- Returns what to call every frame.
function SlayerSigns.new(folder: Instance, factor: number): () -> ()
	local marks: { [Body]: Mark } = {}
	return function()
		local own = Bodies.mine()
		local rules: any = if own then own.Character.Passive.Params else nil
		local applies = own ~= nil and rules ~= nil and rules.PerHealth ~= nil
		for body, mark in marks do
			if not applies or Bodies.get(body.Id) ~= body then
				mark.Board:Destroy()
				marks[body] = nil
			end
		end
		if not own or not applies then
			return
		end
		local mine = (own.Model:GetAttribute("Health") :: number?) or 0
		for id, body in Bodies.all() do
			local health = (body.Model:GetAttribute("Health") :: number?) or 0
			local bonus = Slayer.bonus(rules, mine, health)
			local shows = not Now.State.InScene
				and id > 0
				and not body.IsLocal
				and mine > 0
				and health > 0
				and bonus >= rules.ShowFrom
				and body.Model:GetAttribute("Hidden") ~= true
				and not Doubles.isCovered(body)
				and (body.Root.Position - own.Root.Position).Magnitude <= rules.ShowWithin
			local mark = marks[body]
			if shows and not mark then
				mark = make(body, folder, factor)
				marks[body] = mark
			end
			if mark then
				mark.Board.Enabled = shows
				local percent = math.floor(bonus * 100 + 0.5)
				if percent ~= mark.Shown then
					mark.Shown = percent
					mark.Text.Text = `+{percent}%`
				end
			end
		end
	end
end

return SlayerSigns
