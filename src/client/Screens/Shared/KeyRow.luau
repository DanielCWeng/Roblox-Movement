--!strict
--[[
	KeyRow: the buttons of one step, in the order they are pressed: one alone, one after the other, or a whole combo. Several
	punches in a row are one picture that says how many are still to come. What is done is green, the one to press is red and
	larger. The prompt of the lesson and the coach of the first combo both show it.
]]

local BigKey = require("../Kit/BigKey")
local ComboWalk = require("@game/ReplicatedStorage/Shared/Core/ComboWalk")
local Make = require("../Kit/Make")
local Sign = require("../Kit/Sign")
local Signs = require("../Signs")
local Write = require("../Kit/Write")

export type Item = { Button: string, Sign: string, Times: number }
export type KeyRow = {
	Frame: Frame,
	Width: number,
	show: (KeyRow, done: number, isAsked: boolean) -> (), -- every frame. done: presses, over all of them
	fill: (KeyRow, share: number?) -> (), -- the button to press is being held
}

local CURRENT = 1.28 -- how much larger the one to press is, in a row of several
local BETWEEN = 0.56 -- of a key, from one to the next
local ARROW, ARROW_LARGE, LARGE_FROM = 12, 24, 50 -- between two keys; a large one between keys from that size on
local COUNT = 0.4 -- "x3", of a key

local KeyRow = {}
KeyRow.__index = KeyRow

-- The steps of a combo as items: punches in a row are one.
function KeyRow.ofCombo(character: any, steps: { string }): { Item }
	local items: { Item } = {}
	for i, step in steps do
		local last = items[#items]
		if ComboWalk.isPunch(step) and last and ComboWalk.isPunch(steps[i - 1]) then
			last.Times += 1
		else
			table.insert(items, {
				Button = ComboWalk.button(character, step) or "M1",
				Sign = if ComboWalk.isPunch(step) then Signs.button("Punch") else Signs.move(character, step),
				Times = 1,
			})
		end
	end
	return items
end

-- size: of one key. Its frame is as high as that; the one to press reaches a little over it.
function KeyRow.new(items: { Item }, size: number, props: { [string]: any }): KeyRow
	props.Name = "KeyRow"
	local frame = Make("Frame", props)
	local parts = {}
	local gap = math.floor(size * BETWEEN)
	local x = 0
	for i, item in items do
		local place = Make("Frame", { Name = `Key{i}`, AnchorPoint = Vector2.new(0.5, 0.5), Parent = frame })
		local key = BigKey.new(item.Button, size, item.Sign, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Parent = place,
		})
		place.Size = UDim2.fromOffset(key.Width, size)
		place.Position = UDim2.new(0, x + key.Width / 2, 0.5, 0)
		local count = if item.Times > 1
			then Write.over(place, `x{item.Times}`, {
				Name = "Count",
				Font = "Display",
				TextSize = math.floor(size * COUNT),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.95, 0.9),
				Size = UDim2.fromOffset(size, math.floor(size * COUNT)),
				ZIndex = 6,
			})
			else nil
		parts[i] = { Key = key, Count = count, Place = place, Scale = Make("UIScale", { Parent = place }), Left = -1 }
		x += key.Width
		if i < #items then
			Sign(Signs.button("Right"), {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0, x + gap / 2, 0.5, 0),
				Size = if size >= LARGE_FROM then ARROW_LARGE else ARROW,
				Parent = frame,
			}, { Paper = "Rule" })
			x += gap
		end
	end
	frame.Size = UDim2.fromOffset(x, size)
	return setmetatable({ Frame = frame, Width = x, Items = items, Parts = parts, Current = nil }, KeyRow) :: any
end

function KeyRow.show(self: any, done: number, isAsked: boolean)
	local before = 0
	self.Current = nil
	for i, item in self.Items :: { Item } do
		local part = self.Parts[i]
		local left = math.clamp(before + item.Times - done, 0, item.Times)
		local isNext = left > 0 and done >= before
		if isNext then
			self.Current = part.Key
		end
		part.Key:set(if left == 0 then "Done" elseif isNext and isAsked then "Now" else "Later")
		part.Key:breathe()
		local scale = if isNext and #self.Items > 1 then CURRENT else 1
		if part.Scale.Scale ~= scale then
			part.Scale.Scale = scale
			part.Place.ZIndex = if isNext then 3 else 1
		end
		if part.Count and part.Left ~= left then
			part.Left = left
			part.Count.Text = `x{left}`
			part.Count.Visible = left > 0
		end
		before += item.Times
	end
end

function KeyRow.fill(self: any, share: number?)
	if self.Current then
		self.Current:fill(share)
	end
end

return KeyRow
