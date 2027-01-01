--!strict
--[[
	Panel: the wall with the vote. On top what the chat is choosing between, the bar that says who leads, and how long it still
	takes; under it the rule that holds now and what it asks of whoever reads it. Everybody inside sees the same.
]]

local Build = require("../../../Model/Build")
local Chat = require("./Chat")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Look = require("../Look")

export type Panel = {
	Open: (left: string, right: string, endsAt: number) -> (),
	Share: (share: number) -> (),
	Rule: (id: string?, side: string?) -> (),
	Shout: (words: string?) -> (), -- over everything else
	Step: () -> (),
}

-- What a rule is called, and what to do about it. Left is the sisters', Right the guests'.
local RULES: { [string]: { string } } = {
	Encore = { "ENCORE", "The sisters' punches hit harder" },
	GuestStar = { "GUEST STAR", "The opponents hit harder" },
	FreezeDance = { "FREEZE DANCE", "Stand still when the music stops" },
	FastForward = { "FAST FORWARD", "The opponents run faster" },
	SpotOn = { "SPOT ON", "Stay out of the light or you take more damage" },
	TeaBreak = { "TEA BREAK", "The opponents slowly heal" },
}
local EBONY = Build.rgb(Config.Art.Colors.Ebony)
local COLORS = { Left = Look.Pink, Right = Look.Brass }

local Panel = {}

function Panel.new(face: BasePart): Panel
	local gui = Chat.surface(face, 18)
	local function bar(at: UDim2, size: UDim2, color: Color3): Frame
		local frame = Instance.new("Frame")
		frame.Position, frame.Size, frame.BackgroundColor3, frame.BorderSizePixel = at, size, color, 0
		frame.Parent = gui
		return frame
	end
	local label = function(x: number, y: number, wide: number, high: number, color: Color3, side: string?)
		return Chat.label(gui, UDim2.fromScale(x, y), UDim2.fromScale(wide, high), "", color, side)
	end
	local title = label(0.05, 0.03, 0.9, 0.11, Look.Paper)
	local left = label(0.04, 0.17, 0.42, 0.13, COLORS.Left, "Left")
	local right = label(0.54, 0.17, 0.42, 0.13, COLORS.Right, "Right")
	local back = bar(UDim2.fromScale(0.04, 0.32), UDim2.fromScale(0.92, 0.12), COLORS.Right)
	local mine = bar(UDim2.fromScale(0.04, 0.32), UDim2.fromScale(0.46, 0.12), COLORS.Left)
	local middle = bar(UDim2.fromScale(0.4965, 0.3), UDim2.fromScale(0.007, 0.16), Look.Paper)
	local plate = bar(UDim2.fromScale(0, 0.52), UDim2.fromScale(1, 0.48), EBONY)
	local now = Chat.label(plate, UDim2.fromScale(0.04, 0.06), UDim2.fromScale(0.92, 0.52), "", Look.Paper)
	local asks = Chat.label(plate, UDim2.fromScale(0.04, 0.62), UDim2.fromScale(0.92, 0.28), "", Look.Paper)
	local shout = Chat.label(gui, UDim2.fromScale(0.04, 0.12), UDim2.fromScale(0.92, 0.76), "", Look.Paper)
	local rest: { GuiObject } = { title, left, right, back, mine, middle, plate }
	local ends = 0
	local isOpen = false

	local self: Panel = {
		Open = function(one, other, endsAt)
			isOpen, ends = true, endsAt
			left.Text, right.Text = RULES[one][1], RULES[other][1]
			mine.Size = UDim2.fromScale(0.46, 0.12)
		end,
		Share = function(share)
			mine.Size = UDim2.fromScale(0.92 * share / 100, 0.12)
		end,
		Rule = function(id, side)
			local rule = if id then RULES[id] else nil
			now.Text = if rule then rule[1] else "GOOD EVENING, CHAT"
			asks.Text = if rule then rule[2] else "Every hit brings votes for your side"
			local color = if rule and side then (COLORS :: any)[side] else Look.Teal
			plate.BackgroundColor3 = color
			now.TextColor3 = if side == "Right" then EBONY else Look.Paper
			asks.TextColor3 = now.TextColor3
			isOpen = false
		end,
		Shout = function(words)
			for _, item in rest do
				item.Visible = words == nil
			end
			shout.Text = words or ""
		end,
		Step = function()
			local seconds = math.max(0, math.ceil(ends - workspace:GetServerTimeNow()))
			title.Text = if isOpen then `THE CHAT DECIDES: {seconds}` else "WE ARE LIVE"
			for _, item in { left, right, back, mine, middle } :: { GuiObject } do
				item.Visible = isOpen and shout.Text == ""
			end
		end,
	}
	self.Rule(nil, nil)
	return self
end

return Panel
