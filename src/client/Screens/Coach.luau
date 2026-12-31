--!strict
--[[
	Coach: the first combo of a character over the health bar, in the first fights only: punches, a skill, punches, a skill,
	each with its key. What has landed is green, what comes next has a brass frame, and at the moment its press would land
	the frame turns white and thick, its key brass, and it jumps, together with the button itself. Shared/ComboCoach knows how far it is.
]]

local Box = require("./Kit/Box")
local ClientTypes = require("../ClientTypes")
local ComboCoach = require("./Shared/ComboCoach")
local ComboWalk = require("@game/ReplicatedStorage/Shared/Core/ComboWalk")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local KeyCap = require("./Kit/KeyCap")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Mine = require("./Shared/Mine")
local Motion = require("./Kit/Motion")
local Newcomer = require("./Shared/Newcomer")
local Now = require("./Shared/Now")
local Practice = require("./Shared/Practice")
local Shape = require("./Kit/Shape")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Theme = require("./Kit/Theme")
local Words = require("./Words")
local Write = require("./Kit/Write")

-- One square: several punches in a row share one, with a pip for each.
type Group = { Step: string, From: number, To: number }
type Square = { Group: Group, Face: Frame, Edge: Frame, Key: Frame?, Scale: UIScale, Pips: { Frame }, Ink: Theme.Tint }

local TIMES = Config.Game.Coach.Times
local SQUARE, GAP = 50, 14
local SQUARE_COMPACT, GAP_COMPACT = 44, 10
local PIP = 9
local TEXT = 104 -- wide, to the left of the squares; on a phone over them, where the bar and the thumb leave no room beside
local LINE, LINE_UP = 18, 10 -- how high the line is, and how far over the squares
local OVER_CLOCK = 48 -- a phone held sideways has the chess clock at the end of the row, once it is there
local WAITING = 0.3 -- how see-through the line gets while a skill of it is cooling down
local POP = 1.3
local LIT_LINE = 5 -- the frame of a square that lights up

local Coach = { Order = Look.Layers.Hud }

function Coach.Shows(now: Now.Now): boolean
	return now.Phase == "Playing"
		and now.HasBody
		and not (now.Card or now.InScene)
		and now.Page == nil
		and not (now.InBay and Practice.Trying ~= nil)
		and ComboCoach.teaches()
end

Coach.start = ComboCoach.start

-- The middle of its lower edge, seen from the middle of the lower edge of the screen: over what Screens/Hud has there.
local function place(shape: Shape.Shape): UDim2
	if shape.Touch and shape.Portrait then
		return UDim2.new(0.5, 0, 1, -330)
	elseif shape.Touch then
		local up = if Newcomer.shows("Clock") then OVER_CLOCK else 0
		return UDim2.new(0.5, math.min(-8, shape.Width / 2 - 256 - 128), 1, -56 - up)
	end
	return UDim2.new(0.5, 0, 1, -170)
end

local function groupsOf(steps: { string }): { Group }
	local groups: { Group } = {}
	for i, step in steps do
		local last = groups[#groups]
		if last and ComboWalk.isPunch(step) and ComboWalk.isPunch(last.Step) then
			last.To = i
		else
			table.insert(groups, { Step = step, From = i, To = i })
		end
	end
	return groups
end

local function pipsOf(face: Frame, count: number): { Frame }
	local pips: { Frame } = {}
	local from = -(count * (PIP + 3) - 3) / 2
	for i = 1, if count > 1 then count else 0 do
		pips[i] = Make("Frame", {
			Name = `Pip{i}`,
			Position = UDim2.new(0.5, from + (i - 1) * (PIP + 3), 1, -PIP - 3),
			Size = UDim2.fromOffset(PIP, PIP),
			BackgroundColor3 = "Walnut",
			ZIndex = 3,
			Parent = face,
		}, { Make("UIStroke", { Color = "Ebony", Thickness = 1 }) })
	end
	return pips
end

local function square(parent: Frame, character: any, group: Group, x: number, size: number): Square
	local colors = Theme.character(character)
	local isPunch = ComboWalk.isPunch(group.Step)
	local face, whole = Box({
		Name = `Step{group.From}`,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(x + size / 2, size / 2),
		Size = UDim2.fromOffset(size, size),
		Parent = parent,
	}, { Face = colors.Ink })
	Sign(if isPunch then Signs.button("Punch") else Signs.move(character, group.Step), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, if isPunch then -5 else 0),
		Size = if isPunch then 24 else 36,
		Parent = face,
	}, { Paper = "Ivory", Main = if isPunch then "Ivory" else colors.Main, Accent = colors.Accent })
	local key = KeyCap.of(ComboWalk.button(character, group.Step) or "M1", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(4, 2),
		TextSize = Look.Tiny,
		Size = if isPunch then UDim2.fromOffset(38, 20) else UDim2.fromOffset(24, 22),
		ZIndex = 4,
		Parent = face,
	})
	return {
		Group = group,
		Face = face,
		Edge = whole:FindFirstChild("Edge") :: Frame,
		Key = key,
		Scale = Make("UIScale", { Parent = whole }),
		Pips = pipsOf(face, group.To - group.From + 1),
		Ink = colors.Ink,
	}
end

local function paint(squares: { Square }, done: number, broke: number?, isLit: boolean)
	local next = done + 1
	for _, one in squares do
		local group = one.Group
		local isNext = next >= group.From and next <= group.To
		local lit = isNext and isLit
		local line = if lit then LIT_LINE else Look.Line
		one.Face.Position = UDim2.fromOffset(line, line)
		one.Face.Size = UDim2.new(1, -2 * line, 1, -2 * line)
		one.Face.BackgroundColor3 = Theme.color(if done >= group.To then "Mint" else one.Ink)
		one.Edge.BackgroundColor3 = Theme.color(
			if lit then "Ivory" elseif isNext and broke == next then "Flag" elseif isNext then "Brass" else "Ebony"
		)
		if one.Key then
			one.Key.BackgroundColor3 = Theme.color(if lit then "Brass" else "Ivory")
		end
		for i, pip in one.Pips do
			pip.BackgroundColor3 = Theme.color(if group.From + i - 1 <= done then "Brass" else "Walnut")
		end
		if lit then
			Motion.pop(one.Scale, POP)
		end
	end
end

function Coach.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local small = shape.Compact or shape.Portrait
	local size, gap = if small then SQUARE_COMPACT else SQUARE, if small then GAP_COMPACT else GAP
	local frame = Make("Frame", {
		Name = "Coach",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = place(shape),
		Size = UDim2.fromOffset(4 * (size + gap) - gap, size),
		Parent = root,
	})
	local line = Write.over(frame, "", { Name = "Line", TextSize = Look.Small })
	-- While the row is away the line stands in its place.
	local function layLine(waits: boolean)
		local isBeside = not small and not waits
		line.TextWrapped = isBeside
		line.TextXAlignment = if isBeside then Enum.TextXAlignment.Right else Enum.TextXAlignment.Center
		line.AnchorPoint = if isBeside then Vector2.new(1, 0) else Vector2.new(0.5, 1)
		line.Size = if isBeside then UDim2.new(0, TEXT, 1, 0) else UDim2.fromOffset(TEXT * 2, LINE)
		line.Position = if isBeside
			then UDim2.fromOffset(-gap, 0)
			elseif waits then UDim2.fromScale(0.5, 1)
			else UDim2.new(0.5, 0, 0, -LINE_UP)
	end
	local row = Make("Frame", { Name = "Row", Size = UDim2.fromScale(1, 1), Parent = frame })
	local squares: { Square } = {}
	local whose, looks = "", ""

	return function()
		ComboCoach.step()
		local route = ComboCoach.Route
		if not route then
			return
		end
		if whose ~= route.Character.Id then
			whose, looks, squares = route.Character.Id, "", {}
			row:ClearAllChildren()
			local groups = groupsOf(route.Steps)
			for i, group in groups do
				squares[i] = square(row, route.Character, group, (i - 1) * (size + gap), size)
			end
			frame.Size = UDim2.fromOffset(#groups * (size + gap) - gap, size)
		end
		frame.Position = place(shape)
		ComboCoach.Top = size - frame.Position.Y.Offset + if small then LINE_UP + LINE else 0
		local isLit = ComboCoach.Lit ~= nil
		local waits = route.Done == 0 and not isLit and ComboCoach.ReadyIn > 0.05
		line.Text = if waits
			then Words.coachWaits(math.ceil(ComboCoach.ReadyIn))
			else Words.coachLine((Mine.get("Combos")[whose] or 0) + 1, TIMES)
		line.TextTransparency = if waits then WAITING else 0
		row.Visible = not waits
		layLine(waits)
		local now = `{route.Done}/{route.Broke}/{isLit}`
		if now ~= looks then
			looks = now
			paint(squares, route.Done, route.Broke, isLit)
		end
	end
end

return Coach
