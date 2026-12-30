--!strict
--[[
	Problem: when something is wrong, one sentence about what it means for you and one thing to do. Never a code, never a
	dead end: the button always leads back into the game.
]]

local ClientState = require("../Modes/ClientState")
local ClientTypes = require("../ClientTypes")
local Focus = require("./Kit/Focus")
local Line = require("./Shared/Line")
local Look = require("./Kit/Look")
local Motion = require("./Kit/Motion")
local Now = require("./Shared/Now")
local Shape = require("./Kit/Shape")
local Sheet = require("./Kit/Sheet")
local Sign = require("./Kit/Sign")
local Signs = require("./Signs")
local Tile = require("./Kit/Tile")
local Words = require("./Words")
local Write = require("./Kit/Write")

local Problem = { Order = Look.Layers.Cards + 1, Holds = true }

local seen: { [string]: boolean } = {} -- read and put away

local function which(): string?
	local state: any = ClientState.State
	if state.Closing then
		return if seen.Closing then nil else "Closing"
	elseif Line.isQuiet() then
		return if seen.Lost then nil else "Lost"
	elseif state.ProfileSafe == false and not seen.Profile then
		return "Profile"
	end
	seen.Lost = nil :: any -- it came back; the next time counts again
	return nil
end

function Problem.Shows(now: Now.Now): boolean
	return now.Phase ~= "Loading" and now.Phase ~= "Title" and not now.InScene and which() ~= nil
end

function Problem.start()
	Line.start()
end

function Problem.build(root: Frame, maid: ClientTypes.Maid, shape: Shape.Shape): (number) -> ()
	local whole: Frame? = nil
	local known: string? = nil
	local seconds: TextLabel? = nil
	local function clear()
		if whole then
			Focus.release(root)
			whole:Destroy()
			whole, seconds = nil, nil
		end
	end
	maid:Add(clear)

	local function draw(id: string)
		local text = Words.Problems[id]
		local width = math.min(440, shape.Width - 24)
		local face, made = Sheet({
			Name = "Problem",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(width, 224),
			Parent = root,
		}, { Rules = 3, RulesFrom = 66 })
		whole = made
		Sign(Signs.button("Warning"), {
			Position = UDim2.fromOffset(14, 10),
			Size = 36,
			Parent = face,
		}, { Paper = "Flag" })
		Write.fit(face, text.Title, 16, {
			Font = "Display",
			TextSize = Look.Title - 2,
			Position = UDim2.fromOffset(62, 9),
			Size = UDim2.new(1, -(if id == "Closing" then 118 else 76), 0, 38),
		})
		Write.text(face, text.Text, {
			TextSize = Look.Body,
			Position = UDim2.fromOffset(18, 60),
			Size = UDim2.new(1, -36, 0, 80),
			AutomaticSize = Enum.AutomaticSize.None,
		})
		if id == "Closing" then
			seconds = Write.line(face, "", {
				Name = "Seconds",
				Font = "Clock",
				TextSize = Look.Title,
				TextXAlignment = Enum.TextXAlignment.Right,
				Position = UDim2.fromOffset(0, 9),
				Size = UDim2.new(1, -16, 0, 38),
			})
		end
		Tile.new({
			Parent = face,
			Text = text.Button,
			Main = true,
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -14, 1, -14),
			Size = UDim2.fromOffset(200, Look.MainHeight),
			OnPress = function()
				seen[id] = true
			end,
		})
		Motion.enter(made, 0, Look.SlideFrom)
		Focus.claim(root)
	end

	return function()
		local id = which()
		if id ~= known then
			known = id
			clear()
			if id then
				draw(id)
			end
		end
		local closing: number? = (ClientState.State :: any).Closing
		if seconds and closing then
			seconds.Text = tostring(math.max(0, math.ceil(closing - workspace:GetServerTimeNow())))
		end
	end
end

return Problem
