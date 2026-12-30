--!strict
--[[
	Row: a line of a list that one can point at: paper, a little darker every second time, brass at the edge when chosen.
	Returns the button; write on it.
]]

local Look = require("./Look")
local Make = require("./Make")
local Sounds = require("../../Sound/Sounds")
local Theme = require("./Theme")

export type Options = {
	Index: number, -- place in the list; decides the shade
	Chosen: boolean?,
	Mine: boolean?, -- about the player: brass ground
	OnPress: (() -> ())?, -- nil: just a line
	Walkable: boolean?, -- just a line, but a gamepad has to be able to go down the list
}

return function(props: { [string]: any }, options: Options): GuiObject
	local plain = if options.Mine then "BrassEdge" elseif options.Index % 2 == 0 then "Paper" else "Ivory"
	props.LayoutOrder = props.LayoutOrder or options.Index
	props.BackgroundColor3 = plain
	props.Name = props.Name or `Row{options.Index}`
	local row = Make(if options.OnPress then "TextButton" else "Frame", props)
	Make("Frame", {
		Name = "Mark",
		Size = UDim2.new(0, 5, 1, 0),
		BackgroundColor3 = "Brass",
		Visible = options.Chosen == true,
		Parent = row,
	})
	Make("Frame", {
		Name = "Line",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, Look.ThinLine - 1),
		BackgroundColor3 = "Rule",
		Parent = row,
	})
	row.Selectable = options.OnPress ~= nil or options.Walkable == true
	local press = options.OnPress
	if press then
		local function light(on: boolean)
			row.BackgroundColor3 = Theme.color(if on then "Rule" else plain)
		end
		row.MouseEnter:Connect(function()
			light(true)
		end)
		row.MouseLeave:Connect(function()
			light(false)
		end)
		row.SelectionGained:Connect(function()
			light(true)
		end)
		row.SelectionLost:Connect(function()
			light(false)
		end)
		row.Activated:Connect(function()
			Sounds.play("Press")
			press()
		end)
	end
	return row
end
