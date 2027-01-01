--!strict
-- OverHead: a red arrow that bobs over somebody's name and says "go there", with how far it still is.

local ClientTypes = require("../../ClientTypes")
local Look = require("../Kit/Look")
local Make = require("../Kit/Make")
local Motion = require("../Kit/Motion")
local Players = game:GetService("Players")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")
local Write = require("../Kit/Write")

local SIZE, WIDE = 48, 240 -- of the arrow; of everything, with the distance to its right
local HEIGHT = 0.95 -- of its own size, over the place where names stand
local BOB = 0.14

local OverHead = {}

-- Returns what to call every frame with whom it is about, or nil.
function OverHead.new(maid: ClientTypes.Maid, factor: number): (ClientTypes.Body?, string?) -> ()
	local board = Make("BillboardGui", {
		Name = "ThisOne",
		Size = UDim2.fromOffset(WIDE * factor, SIZE * factor),
		StudsOffsetWorldSpace = Vector3.new(0, 1.9, 0),
		LightInfluence = 0,
		AlwaysOnTop = true,
		Enabled = false,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	})
	local root = Make("Frame", {
		Size = UDim2.fromScale(1 / factor, 1 / factor),
		Parent = board,
	}, { Make("UIScale", { Scale = factor }) })
	local far = Write.over(root, "", {
		Name = "Far",
		TextSize = Look.Body + 4,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(0.5, SIZE / 2 + 6, 0, 0),
		Size = UDim2.new(0.5, -SIZE / 2 - 6, 1, 0),
	})
	local function arrow(at: number, color: string)
		Sign(Signs.button("Down"), {
			Position = UDim2.new(0.5, -SIZE / 2 + at, 0, at),
			Size = SIZE,
			Parent = root,
		}, { Paper = color })
	end
	arrow(3, "Ebony")
	arrow(0, "Flag")
	maid:Add(board)
	return function(goal, text)
		board.Enabled = goal ~= nil
		if goal then
			board.Adornee = goal.Model:FindFirstChild("Head") or goal.Root
			far.Text = text or ""
			board.SizeOffset = Vector2.new(0, HEIGHT + BOB * Motion.breath())
		end
	end
end

return OverHead
