--!strict
--[[
	Coach: the first combo of a character over the health bar, in the first fights only: the same red keys as in the lesson
	(Shared/KeyRow), and one line over them that says to press them in order. At the moment a press would land its key turns
	red, together with the button itself. Shared/ComboCoach knows how far it is. In a lesson Screens/Lesson shows the row.
]]

local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local ComboCoach = require("./Shared/ComboCoach")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local KeyRow = require("./Shared/KeyRow")
local Look = require("./Kit/Look")
local Make = require("./Kit/Make")
local Mine = require("./Shared/Mine")
local Newcomer = require("./Shared/Newcomer")
local Now = require("./Shared/Now")
local Practice = require("./Shared/Practice")
local Shape = require("./Kit/Shape")
local Words = require("./Words")
local Write = require("./Kit/Write")

local TIMES = Config.Game.Coach.Times
local KEY, KEY_COMPACT = 46, 38
local LINE, LINE_WIDE, LINE_UP = 24, 480, 9 -- how high and wide the line is, and how far over the keys
local OVER_CLOCK = 48 -- a phone held sideways has the chess clock at the end of the row, once it is there
local WAITING = 0.3 -- how see-through the line gets while a skill of it is cooling down

local Coach = { Order = Look.Layers.Hud }

function Coach.Shows(now: Now.Now): boolean
	return now.Phase == "Playing"
		and now.HasBody
		and not (now.Card or now.InScene)
		and now.Page == nil
		and not (now.InBay and Practice.Trying ~= nil)
		and ClientState.State.Tutorial == nil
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

function Coach.build(root: Frame, _maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local small = shape.Compact or shape.Portrait
	local key = if small then KEY_COMPACT else KEY
	local frame = Make("Frame", {
		Name = "Coach",
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(0, key),
		Parent = root,
	})
	local line = Write.over(frame, "", {
		Name = "Line",
		TextSize = if small then Look.Tiny else Look.Body,
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(math.min(LINE_WIDE, shape.Width - 20), LINE),
	})
	local row: KeyRow.KeyRow? = nil
	local whose = ""

	return function()
		ComboCoach.step()
		local route = ComboCoach.Route
		if not route then
			return
		end
		if row and whose ~= route.Character.Id then
			row.Frame:Destroy()
			row = nil
		end
		local keys: KeyRow.KeyRow = row
			or KeyRow.new(KeyRow.ofCombo(route.Character, route.Steps), key, { Parent = frame })
		row, whose = keys, route.Character.Id
		frame.Size = UDim2.fromOffset(keys.Width, key)
		frame.Position = place(shape)
		ComboCoach.Top = key - frame.Position.Y.Offset + LINE_UP + LINE
		local isLit = ComboCoach.Lit ~= nil
		local waits = route.Done == 0 and not isLit and ComboCoach.ReadyIn > 0.05
		line.Text = if waits
			then Words.coachWaits(math.ceil(ComboCoach.ReadyIn))
			else Words.coachLine((Mine.get("Combos")[whose] or 0) + 1, TIMES, shape.Touch)
		line.TextTransparency = if waits then WAITING else 0
		line.Position = if waits then UDim2.fromScale(0.5, 1) else UDim2.new(0.5, 0, 0, -LINE_UP)
		keys.Frame.Visible = not waits
		keys:show(route.Done, isLit)
	end
end

return Coach
