--!strict
--[[
	Choosers: the ways to set something.
		Choosers.switch    a pawn on two squares: left no, right yes
		Choosers.slider    a pawn on a ruler of squares; drag it, or press the tiles beside it
		Choosers.choice    one of a few words, side by side
	All call back at once with the new value; nothing has an "apply" button.
]]

local UserInputService = game:GetService("UserInputService")

local Box = require("./Box")
local Look = require("./Look")
local Make = require("./Make")
local Motion = require("./Motion")
local Sign = require("./Sign")
local Signs = require("../Signs")
local Sounds = require("../../Sound/Sounds")
local Theme = require("./Theme")
local Tile = require("./Tile")

local Choosers = {}

local HANDLE = 32

-- props: Parent, Size, Position ...; set by the caller. Returns a function that shows another value.
function Choosers.switch(props: { [string]: any }, value: boolean, changed: (boolean) -> ()): (boolean) -> ()
	props.Name = props.Name or "Switch"
	props.Size = props.Size or UDim2.fromOffset(100, Look.TileHeight)
	local button = Make("TextButton", props)
	local face = Box({ Size = UDim2.fromScale(1, 1), Parent = button }, { Face = "Walnut", Shadow = 0 })
	local light = Make("Frame", {
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromScale(0.5, 1),
		BackgroundColor3 = "Mint",
		Parent = face,
	})
	local pawn: Frame
	local on = value
	local function show(instantly: boolean?)
		local goal = UDim2.fromScale(if on then 0.75 else 0.25, 0.5)
		light.BackgroundColor3 = Theme.color(if on then "Mint" else "Maple")
		if instantly then
			pawn.Position = goal
		else
			Motion.to(pawn, { Position = goal }, true)
		end
	end
	pawn = Sign(Signs.button("Pawn"), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = 36,
		Parent = face,
	}, { Paper = "Ivory" })
	show(true)
	button.Activated:Connect(function()
		on = not on
		Sounds.play("Press")
		show()
		changed(on)
	end)
	return function(wanted)
		on = wanted
		show()
	end
end

local function rounded(value: number, range: { number }): number
	local steps = math.floor((value - range[1]) / range[3] + 0.5)
	return math.clamp(math.floor((range[1] + steps * range[3]) * 1000 + 0.5) / 1000, range[1], range[2])
end

local SQUARES = 8

function Choosers.slider(
	props: { [string]: any },
	range: { number },
	value: number,
	text: (number) -> string,
	changed: (number) -> ()
): (number) -> ()
	props.Name = props.Name or "Slider"
	local frame = Make("Frame", props)
	local side = Look.TileHeight
	local track = Make("Frame", {
		Name = "Track",
		Position = UDim2.new(0, side + 14, 0.5, -Look.TileHeight / 2),
		Size = UDim2.new(1, -2 * side - 28 - 56, 0, Look.TileHeight),
		Active = true, -- a finger on it moves the pawn, not the list
		Parent = frame,
	})
	local ruler = Box({
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 18),
		Parent = track,
	}, { Face = "Walnut", Shadow = 0, Line = 2, Clip = true })
	for i = 1, SQUARES, 2 do
		Make("Frame", {
			Position = UDim2.fromScale((i - 1) / SQUARES, 0),
			Size = UDim2.fromScale(1 / SQUARES, 1),
			BackgroundColor3 = "Maple",
			Parent = ruler,
		})
	end
	local full = Make("Frame", {
		Name = "Full",
		BackgroundColor3 = "Mint",
		BackgroundTransparency = 0.25,
		Parent = ruler,
	})
	local handle = Make("Frame", {
		Name = "Handle",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(HANDLE, HANDLE + 6),
		ZIndex = 3,
		Parent = track,
	})
	Sign(Signs.button("Pawn"), {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = 24,
		Parent = Box({ Size = UDim2.fromScale(1, 1), Parent = handle }, { Face = "Brass" }),
	}, { Paper = "Ebony" })
	local number = Make("TextLabel", {
		Name = "Value",
		Font = "Clock",
		TextSize = Look.Body,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(54, 24),
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = frame,
	})
	local now = value
	local function show()
		local share = (now - range[1]) / (range[2] - range[1])
		full.Size = UDim2.fromScale(share, 1)
		handle.Position = UDim2.fromScale(share, 0.5)
		number.Text = text(now)
	end
	local function set(wanted: number)
		wanted = rounded(wanted, range)
		if wanted ~= now then
			now = wanted
			show()
			changed(now)
		end
	end
	local step = math.max(range[3], (range[2] - range[1]) / 20)
	for i, sign in { "Left", "Right" } do
		Tile.new({
			Parent = frame,
			Name = `{props.Name}{sign}`,
			Sign = sign,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = if i == 1 then UDim2.fromScale(0, 0.5) else UDim2.new(1, -side - 56, 0.5, 0),
			Size = UDim2.fromOffset(side, Look.TileHeight),
			OnPress = function()
				set(now + (if i == 1 then -step else step))
			end,
		})
	end
	local function follow(x: number)
		local share = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
		set(range[1] + math.clamp(share, 0, 1) * (range[2] - range[1]))
	end
	local dragging: InputObject? = nil
	track.InputBegan:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			dragging = input
			follow(input.Position.X)
		end
	end)
	local moved = UserInputService.InputChanged:Connect(function(input: InputObject)
		if
			dragging
			and (
				input == dragging
				or (
					dragging.UserInputType == Enum.UserInputType.MouseButton1
					and input.UserInputType == Enum.UserInputType.MouseMovement
				)
			)
		then
			follow(input.Position.X)
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(input: InputObject)
		if input == dragging then
			dragging = nil
			Sounds.play("Press")
		end
	end)
	frame.Destroying:Connect(function()
		moved:Disconnect()
		ended:Disconnect()
	end)
	show()
	return function(wanted)
		now = wanted
		show()
	end
end

-- names: what to write, if not the values themselves.
function Choosers.choice(
	props: { [string]: any },
	values: { any },
	value: any,
	changed: (any) -> (),
	names: { string }?,
	perRow: number?
): (any) -> ()
	props.Name = props.Name or "Choice"
	local columns = math.min(perRow or #values, #values)
	local rows = math.ceil(#values / columns)
	local gap = Look.Gap
	props.Size = props.Size or UDim2.new(1, 0, 0, rows * Look.TileHeight + (rows - 1) * gap)
	local frame = Make("Frame", props)
	local wide = UDim2.new(1 / columns, -gap * (columns - 1) / columns, 0, Look.TileHeight)
	local tiles: { [any]: Tile.Tile } = {}
	local function show(chosen: any)
		for one, tile in tiles do
			tile:set({ Chosen = one == chosen })
		end
	end
	for i, one in values do
		local word = if names then names[i] else tostring(one)
		tiles[one] = Tile.new({
			Parent = frame,
			Text = word,
			Name = `{props.Name}{word}`,
			TextSize = Look.Small,
			-- Placed by hand: a grid breaks the line when rounding makes the cells a hair too wide.
			Position = UDim2.new(
				((i - 1) % columns) / columns,
				((i - 1) % columns) * gap / columns,
				0,
				math.floor((i - 1) / columns) * (Look.TileHeight + gap)
			),
			Size = wide,
			Chosen = one == value,
			OnPress = function()
				show(one)
				changed(one)
			end,
		})
		-- Beside each other for a gamepad too: at the end of a scrolled list a button below it could otherwise lie nearer.
		if (i - 1) % columns > 0 then
			local left, right = tiles[values[i - 1]].Button, tiles[one].Button
			left.NextSelectionRight, right.NextSelectionLeft = right, left
		end
	end
	return show
end

return Choosers
