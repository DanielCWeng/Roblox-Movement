--!strict
-- OverHead: a brass arrow that bobs over somebody's name and says "this one".

local ClientTypes = require("../../ClientTypes")
local Make = require("../Kit/Make")
local Motion = require("../Kit/Motion")
local Players = game:GetService("Players")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")

local SIZE = 36
local HEIGHT = 1.15 -- of its own size, over the place where names stand
local BOB, BOBS_PER_SECOND = 0.16, 1.4

local OverHead = {}

-- Returns what to call every frame with whom it is about, or nil.
function OverHead.new(maid: ClientTypes.Maid, factor: number): (ClientTypes.Body?) -> ()
	local board = Make("BillboardGui", {
		Name = "ThisOne",
		Size = UDim2.fromOffset(SIZE * factor, SIZE * factor),
		StudsOffsetWorldSpace = Vector3.new(0, 1.9, 0),
		LightInfluence = 0,
		AlwaysOnTop = true,
		Enabled = false,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	})
	Sign(Signs.button("Down"), { Size = SIZE * factor, Parent = board }, { Paper = "Brass", Main = "Brass" })
	maid:Add(board)
	return function(goal)
		board.Enabled = goal ~= nil
		if goal then
			board.Adornee = goal.Model:FindFirstChild("Head") or goal.Root
			local bob = if Motion.isReduced() then 0 else math.sin(os.clock() * BOBS_PER_SECOND * 2 * math.pi) * BOB
			board.SizeOffset = Vector2.new(0, HEIGHT + bob)
		end
	end
end

return OverHead
