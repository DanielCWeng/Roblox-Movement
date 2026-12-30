--!strict
--[[
	Loading: the logo with its clock running, a line of advice, and a bar that only moves when something has really arrived:
	the place, the player's things, the body. At the end the board it stands on opens square by square.
]]

local Bodies = require("../Bodies")
local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Logo = require("./Shared/Logo")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local Shape = require("./Kit/Shape")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Box = require("./Kit/Box")
local Squares = require("./Kit/Squares")
local Words = require("./Words")
local Write = require("./Kit/Write")

local SQUARES = 8
local TIP_SECONDS = 4
local OPEN_SECONDS = 0.55

local Loading = { Order = Look.Layers.Curtain, Whole = true }

local opened = 0 -- 1: gone, and never back

function Loading.Shows(now: Now.Now): boolean
	return now.Phase == "Loading" or opened < 1
end

-- What has arrived, of what one waits for.
local function share(): number
	local have = 0
	have += if game:IsLoaded() then 1 else 0
	have += if next(ClientState.State.Profile) ~= nil then 1 else 0
	have += if Bodies.mine() ~= nil then 1 else 0
	return have / 3
end

function Loading.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local squares = Squares(root, shape)
	squares(1 - opened)
	local content = Make("Frame", {
		Name = "Content",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
		Parent = root,
	})
	local width = if shape.Compact and not shape.Portrait then 190 elseif shape.Compact then 230 else 340
	local _, tick =
		Logo.new({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Parent = content }, width)
	local side = if shape.Compact then 26 else 34
	local bar = Box({
		Name = "Bar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if shape.Compact then -72 else -112),
		Size = UDim2.fromOffset(SQUARES * side + 6, side + 6),
		Parent = content,
	}, { Face = "Ivory" })
	local fields = {}
	for i = 1, SQUARES do
		fields[i] = Make("Frame", {
			Name = "Field",
			Position = UDim2.fromOffset((i - 1) * side, 0),
			Size = UDim2.fromOffset(side, side),
			BackgroundColor3 = if i % 2 == 0 then "Ivory" else "Maple",
			Parent = bar,
		})
	end
	local function piece(name: string): Frame
		return Sign(Signs.button(name), {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = 24,
			ZIndex = 2,
			Visible = false,
			Parent = bar,
		}, { Paper = "Ebony", Main = "Ebony" })
	end
	-- A pawn walks to the last square. What it becomes there, everybody knows.
	local pawn, queen = piece("Pawn"), piece("Queen")
	Write.over(content, Words.Setting, {
		TextSize = Look.Small,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, if shape.Compact then -112 else -160),
		Size = UDim2.new(1, 0, 0, 24),
	})
	local tip = Write.text(content, "", {
		Name = "Tip",
		TextColor3 = "Ivory",
		TextXAlignment = Enum.TextXAlignment.Center,
		TextSize = if shape.Compact then Look.Body else Look.Big,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, if shape.Compact then -60 else -92),
		Size = UDim2.new(0.86, 0, 0, 50),
		AutomaticSize = Enum.AutomaticSize.None,
	})
	local first = math.random(#Words.LoadingTips)
	local walked = 0
	local since = 0
	return function(dt)
		since += dt
		tick()
		tip.Text = Words.LoadingTips[(first + math.floor(since / TIP_SECONDS)) % #Words.LoadingTips + 1]
		walked += (share() - walked) * math.min(1, dt * 6)
		local at = math.clamp(math.floor(walked * SQUARES + 0.2), 1, SQUARES)
		for i, field in fields do
			field.BackgroundTransparency = if i <= at then 0 else 0.45
		end
		pawn.Position = UDim2.fromOffset((at - 0.5) * side, side / 2)
		queen.Position = pawn.Position
		pawn.Visible = at < SQUARES
		queen.Visible = at == SQUARES
		if Now.State.Phase == "Loading" then
			opened = 0
			squares(1)
			content.Visible = true
		else
			content.Visible = false
			opened = if Motion.isReduced() then 1 else math.min(1, opened + dt / OPEN_SECONDS)
			squares(1 - opened)
		end
	end
end

return Loading
