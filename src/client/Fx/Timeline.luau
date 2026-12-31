--!strict
--[[
	Timeline: everything that is drawn for a moment and then gone. One loop for all effects.
	draw(t) is called every frame with t from 0 to 1 and must show the same picture for the same t.
]]

local RunService = game:GetService("RunService")

local Whose = require("./Whose")

export type Item = {
	Age: number,
	Seconds: number,
	Draw: (t: number) -> (),
	Over: (() -> ())?,
	Clock: (() -> number)?, -- another clock than real time: a body's own
	Began: number,
	Stopped: boolean,
	Quiet: boolean, -- of somebody else's fight
}

local Timeline = {}

local items: { Item } = {}

local function finish(item: Item)
	if not item.Stopped then
		item.Stopped = true
		if item.Over then
			local before = Whose.set(item.Quiet)
			item.Over()
			Whose.set(before)
		end
	end
end

-- Returns a function that ends it early. delay: seconds before it begins.
function Timeline.add(
	seconds: number,
	draw: (t: number) -> (),
	over: (() -> ())?,
	delay: number?,
	clock: (() -> number)?
): () -> ()
	local item: Item = {
		Age = -(delay or 0),
		Seconds = math.max(seconds, 1 / 120),
		Draw = draw,
		Over = over,
		Clock = clock,
		Began = if clock then clock() + (delay or 0) else 0,
		Stopped = false,
		Quiet = Whose.isQuiet(),
	}
	table.insert(items, item)
	if item.Age >= 0 then
		draw(0)
	end
	return function()
		finish(item)
	end
end

local afterwards: ((dt: number) -> ())? = nil

function Timeline.step(dt: number)
	Whose.set(false) -- one that failed in the frame before may have left it
	for i = #items, 1, -1 do
		local item = items[i]
		if item.Stopped then
			table.remove(items, i)
			continue
		end
		item.Age = if item.Clock then item.Clock() - item.Began else item.Age + dt
		if item.Age >= item.Seconds then
			table.remove(items, i)
			Whose.set(item.Quiet)
			item.Draw(1) -- however long the frame was, everything ends where it should
			finish(item)
		elseif item.Age >= 0 then
			Whose.set(item.Quiet)
			item.Draw(item.Age / item.Seconds)
		end
	end
	Whose.set(false)
	if afterwards then
		afterwards(dt)
	end
end

-- Called in every frame once all of this is in its place: what looks at the finished picture (View/ClearViewSystem).
function Timeline.afterwards(fn: (dt: number) -> ())
	afterwards = fn
end

RunService.RenderStepped:Connect(Timeline.step)

return Timeline
