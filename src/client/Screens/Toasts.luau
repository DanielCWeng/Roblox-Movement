--!strict
--[[
	Toasts: small slips of paper at the right edge: what you got, what you earned, and what went wrong, in one sentence.
	At most two at once. Rewards for the same blow come together on one slip.
]]

local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Column = require("./Shared/Column")
local KnockoutStamp = require("./KnockoutStamp")
local Lesson = require("./Lesson")
local Look = require("./Kit/Look")
local Motion = require("./Kit/Motion")
local Newcomer = require("./Shared/Newcomer")
local Notice = require("./Shared/Notice")
local Now = require("./Shared/Now")
local Shape = require("./Kit/Shape")
local Sheet = require("./Kit/Sheet")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local TopPlace = require("./Shared/TopPlace")
local Words = require("./Words")
local Write = require("./Kit/Write")

type Toast = { Big: string, Small: string?, Sign: string, Ink: string, Seconds: number, Wraps: boolean? }
type Reward = { Pawns: number, Xp: number, Reason: string?, At: number }
type Shown = { Frame: Frame, Until: number }

local MOST = 2 -- one on a phone
local HEIGHT = 54
local NARROW_RIGHT = 246 -- beside the four buttons of a phone held sideways
local REWARD_SECONDS, NEWS_SECONDS, ERROR_SECONDS = 2.2, 4, 4.5
local TOGETHER_SECONDS = 0.25 -- rewards this close to each other are one slip

local Toasts = { Order = Look.Layers.Toasts }

local waiting: { Toast } = {}
local reward: Reward? = nil

function Toasts.Shows(now: Now.Now): boolean
	return now.Phase ~= "Loading" and now.Phase ~= "Title" and not now.InScene and os.clock() > KnockoutStamp.Until
end

local READ: { [string]: (data: any) -> Toast } = {
	Level = function(data)
		return {
			Big = `{Words.LevelUp} {data.Level}`,
			Small = Words.Reasons.LevelUp,
			Sign = "Up",
			Ink = "Felt",
			Seconds = NEWS_SECONDS,
		}
	end,
	Title = function(data)
		return { Big = data.Name, Small = Words.NewTitle, Sign = "Titles", Ink = "BrassDark", Seconds = NEWS_SECONDS }
	end,
	Secret = function(data)
		return {
			Big = Words.Secrets[data.Id] or Words.Secret,
			Small = `{Words.Secret}: {Words.secretOf(data.Found, data.Of)}`,
			Sign = "Eye",
			Ink = "Walnut",
			Seconds = NEWS_SECONDS,
		}
	end,
	Badge = function(data)
		return { Big = data.Name, Small = Words.NewBadge, Sign = "Tick", Ink = "Felt", Seconds = NEWS_SECONDS }
	end,
	Error = function(data)
		return {
			Big = data.Text or Words.NoAnswer,
			Sign = "Warning",
			Ink = "Flag",
			Seconds = ERROR_SECONDS,
			Wraps = true,
		}
	end,
}

-- Somebody who presses the wrong thing five times wants to read the last answer, not all five one after the other.
local function say(toast: Toast)
	if toast.Wraps then
		for i = #waiting, 1, -1 do
			if waiting[i].Wraps then
				table.remove(waiting, i)
			end
		end
	end
	table.insert(waiting, toast)
end

function Toasts.start()
	ClientState.Toast:Connect(function(kind, data)
		if kind == "Rewards" then
			local now: Reward = reward or { Pawns = 0, Xp = 0, Reason = nil, At = os.clock() }
			now.Pawns += data.Pawns or 0
			now.Xp += data.Xp or 0
			now.Reason = now.Reason or data.Reason
			reward = now
		elseif READ[kind] then
			say(READ[kind](data))
		end
	end)
	Notice.Said:Connect(function(text)
		say(READ.Error({ Text = text }))
	end)
end

local function collectReward()
	local got = reward
	if got and os.clock() - got.At > TOGETHER_SECONDS then
		reward = nil
		local parts = {}
		if got.Pawns > 0 then
			table.insert(parts, `+{got.Pawns} {Words.Pawns}`)
		end
		if got.Xp > 0 then
			table.insert(parts, `+{got.Xp} XP`)
		end
		if #parts > 0 then
			table.insert(waiting, {
				Big = table.concat(parts, "  "),
				Small = got.Reason and (Words.Reasons[got.Reason] or got.Reason) or nil,
				Sign = "Pawn",
				Ink = "Walnut",
				Seconds = REWARD_SECONDS,
			})
		end
	end
end

function Toasts.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local shown: { Shown } = {}
	-- Upright phones have room for one between Roblox's buttons and the right edge; phones held sideways between those and
	-- ours. Next to an open menu everything goes to the left, where one still sees the fight.
	local narrow = shape.Compact and not shape.Portrait
	local most = if shape.Compact then 1 else MOST
	local width = if shape.Portrait and shape.Compact
		then math.min(290, shape.Width - 124)
		elseif narrow then math.min(290, shape.Width - 320)
		else 290
	local beside, taken = false, TopPlace.Taken
	local roomy = width
	local function tall(): number
		return if width < roomy then HEIGHT * 1.6 else HEIGHT
	end
	local function home(index: number): UDim2
		if beside and not shape.Portrait then
			local left = if narrow then width else width + Look.Margin
			return UDim2.fromOffset(left, (if narrow then shape.Top + 6 else 100) + (index - 1) * (HEIGHT + 10))
		elseif shape.Portrait and shape.Compact then
			-- Below our buttons; with a menu over its title, so that the cross stays free.
			return UDim2.new(
				1,
				if beside then -74 else -8,
				0,
				if beside then shape.Top + 4 else shape.Top + 82 + TopPlace.Taken
			)
		elseif narrow then
			return UDim2.new(1, -NARROW_RIGHT, 0, 6 + TopPlace.Taken)
		end
		return UDim2.new(1, -Look.Margin / 2 - Look.Shadow, 0, 270 + (index - 1) * (HEIGHT + 10))
	end
	local function out(): number
		return if beside and not shape.Portrait then -width - 60 else width + 200
	end
	local function draw(toast: Toast)
		local face, whole = Sheet({
			Name = "Toast",
			AnchorPoint = Vector2.new(1, 0),
			Position = home(#shown + 1),
			Size = UDim2.fromOffset(width, tall()),
			Parent = root,
		})
		Sign(Signs.button(toast.Sign), {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = 36,
			Parent = face,
		}, { Paper = toast.Ink })
		local left = 52
		if toast.Wraps then
			Write.text(face, toast.Big, {
				TextSize = Look.Small,
				Position = UDim2.fromOffset(left, 0),
				Size = UDim2.new(1, -left - 8, 1, 0),
				AutomaticSize = Enum.AutomaticSize.None,
				TextYAlignment = Enum.TextYAlignment.Center,
			})
		else
			local high = if toast.Small then 24 else HEIGHT - 6
			Write.line(face, toast.Big, {
				Font = "Display",
				TextSize = Look.Body + 1,
				Position = UDim2.fromOffset(left, 3),
				Size = UDim2.new(1, -left - 6, 0, high),
			})
			Write.line(face, toast.Small or "", {
				TextSize = Look.Tiny + 1,
				TextColor3 = "Quiet",
				Position = UDim2.fromOffset(left, 26),
				Size = UDim2.new(1, -left - 6, 0, 18),
			})
		end
		Motion.enter(whole, out(), 0)
		table.insert(shown, { Frame = whole, Until = os.clock() + toast.Seconds })
	end
	return function()
		collectReward()
		local wants = if narrow
			then Column.isUsed(shape, Now.State)
			else Now.State.PageKind ~= nil and Now.State.PageKind ~= "Middle"
		if beside ~= wants or taken ~= TopPlace.Taken then
			beside, taken = wants, TopPlace.Taken
			width = if beside and narrow then math.min(roomy, Column.width(shape)) else roomy
			for i, one in shown do
				Motion.to(one.Frame, { Position = home(i) }) -- one may still be on its way in
				one.Frame.Size = UDim2.fromOffset(width, tall())
			end
		end
		for i = #shown, 1, -1 do
			if os.clock() > shown[i].Until then
				Motion.leave(shown[i].Frame, out(), 0)
				table.remove(shown, i)
				for j, other in shown do
					Motion.to(other.Frame, { Position = home(j) })
				end
			end
		end
		-- On a phone it would lie on top of a card, a menu or the king one is learning to hit: there good news waits, what
		-- went wrong doesn't. For somebody new it all waits until the first K.O.
		local quiet = Newcomer.isNew()
			or (shape.Compact and (Now.State.Card or Now.State.Page ~= nil or Lesson.Shows(Now.State)))
		for i, toast in waiting do
			if #shown < most and (toast.Wraps or not quiet) then
				draw(table.remove(waiting, i) :: Toast)
				break
			end
		end
	end
end

return Toasts
