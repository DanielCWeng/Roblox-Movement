--[[
	ScreenCheck: reads a player's interface as it stands and lists what a careful eye would complain about: things cut
	off by the edge, text that doesn't fit, is too small or too close to the colour behind it, writing over writing, panels over panels, anything under
	Roblox's own buttons, and buttons too small for a finger. It finds slips, not ugliness: look at the picture too.

	ScreenCheck.run(client) -> { "problem", ... }
]]
local EngineControls = require("./EngineControls")
local Gui = require("./Gui")
local Instances = require("./Instances")
local Text = require("./Text")

local ScreenCheck = {}

local F = Instances.Fields
local PARENT, INFO, CHILDREN = F.parent, F.info, F.children

local FINGER = 48 -- pixels; docs/v3/GAME.md asks for this much
local READABLE = 10 -- pixels of text height
local SLACK = 3 -- pixels two things may share before it counts
local CONTRAST = 2 -- of 21, as web guidelines count it; they ask 3 of large text, but outlines help
local FAINT = 0.7 -- a background more transparent than this is not a panel
local THIN = 8 -- pixels; a line or a corner of the reticle is not a panel either
local COVER = 0.95 -- of the screen's width and height: a flash or a curtain, not a panel
local WRITES = { TextLabel = true, TextButton = true, TextBox = true }
local PATTERN = "Pattern" -- a frame of this name holds a background made of many pieces, like a curtain of squares
local WHOLE = { left = 0, right = 0, top = 0, bottom = 0 }

type Box = { x: number, y: number, w: number, h: number }

local function overlap(a: Box, b: Box): (number, number)
	return math.min(a.x + a.w, b.x + b.w) - math.max(a.x, b.x), math.min(a.y + a.h, b.y + b.h) - math.max(a.y, b.y)
end

local function meet(a: Box, b: Box): Box?
	local w, h = overlap(a, b)
	if w <= SLACK or h <= SLACK then
		return nil
	end
	return { x = math.max(a.x, b.x), y = math.max(a.y, b.y), w = w, h = h }
end

-- What an object says: its own words or the first ones inside it.
local function words(object: any): string?
	if WRITES[object[INFO].name] then
		local text = Text.plain(object)
		if text ~= "" then
			return (string.gsub(text, "%s+", " "))
		end
	end
	for _, c in object[CHILDREN] do
		if c[INFO].isA.GuiObject and c.Visible then
			local found = words(c)
			if found then
				return found
			end
		end
	end
	return nil
end

local function nameOf(item: any): string
	local text = words(item.object)
	if not text then
		return item.object.Name
	end
	return `{item.object.Name} "{if #text > 24 then string.sub(text, 1, 24) .. "..." else text}"`
end

local ALIGN = { Left = 0, Center = 0.5, Right = 1, Top = 0, Bottom = 1 }

-- The part of a label its letters take up, their size, and whether all of it fits.
local function writing(object: any, node: any): (Box, number, boolean)
	local area = node.inner
	local laid = Text.layout(object, area.w, area.h, node.scale)
	local size = math.huge
	for _, line in laid.lines do
		for _, piece in line.runs do
			size = math.min(size, piece.run.size)
		end
	end
	local x = area.x + (area.w - laid.width) * ALIGN[object.TextXAlignment.Name]
	local y = area.y + (area.h - laid.height) * ALIGN[object.TextYAlignment.Name]
	return { x = x, y = y, w = laid.width, h = laid.height }, size, object.TextFits and not laid.cut
end

local function luminance(c: any): number
	local function linear(x: number): number
		return if x <= 0.03928 then x / 12.92 else ((x + 0.055) / 1.055) ^ 2.4
	end
	return 0.2126 * linear(c.R) + 0.7152 * linear(c.G) + 0.0722 * linear(c.B)
end

-- How far the letters stand out from what is painted behind them; nil where that can't be told from colours alone.
local function contrast(object: any): number?
	local behind = object
	while behind and behind[INFO].isA.GuiObject do
		if behind:FindFirstChildOfClass("UIGradient") or behind[INFO].isA.ImageLabel then
			return nil
		end
		if behind.BackgroundTransparency < 0.5 then
			local text = object.TextColor3:Lerp(behind.BackgroundColor3, object.TextTransparency)
			local a, b = luminance(text), luminance(behind.BackgroundColor3)
			return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
		end
		behind = behind[PARENT]
	end
	return nil
end

local function outlined(object: any): boolean
	return object.TextStrokeTransparency < FAINT or object:FindFirstChildOfClass("UIStroke") ~= nil
end

-- Everything visible: panels (the outermost painted boxes), buttons and writing.
local function gather(client: any): ({ any }, { any }, { any })
	local panels, buttons, texts = {}, {}, {}
	local screen = client.screen
	local whole: Box = { x = 0, y = 0, w = screen.width, h = screen.height }

	local function visit(object: any, clip: Box, panel: any)
		if not object[INFO].isA.GuiObject then
			if object[INFO].name == "Folder" then
				for _, c in object[CHILDREN] do
					visit(c, clip, panel)
				end
			end
			return
		end
		local node = Gui.nodeOf(object)
		if
			not object.Visible
			or object.Name == PATTERN
			or not node
			or object[INFO].name == "CanvasGroup" and object.GroupTransparency >= FAINT
		then
			return
		end
		local seen = meet(node, clip)
		local isButton = object[INFO].isA.GuiButton
		local isText = WRITES[object[INFO].name] and Text.plain(object) ~= "" and object.TextTransparency < FAINT
		if seen then
			local item = { object = object, box = node, seen = seen }
			local curtain = node.w >= screen.width * COVER and node.h >= screen.height * COVER
			if
				not panel
				and not curtain
				and object.BackgroundTransparency < FAINT
				and math.min(node.w, node.h) >= THIN
			then
				panel = item
				table.insert(panels, item)
			end
			item.panel = panel
			if isButton and object.Active ~= false and not curtain then
				table.insert(buttons, item)
			end
			if isText then
				local box, size, fits = writing(object, node)
				local visible = meet(box, clip)
				if visible then
					item.letters, item.size, item.fits = visible, size, fits
					item.full = box
					table.insert(texts, item)
				end
			end
		end
		local within = if object.ClipsDescendants then seen else clip
		if within then
			for _, c in object[CHILDREN] do
				visit(c, within, panel)
			end
		end
	end

	local gui = client.player:FindFirstChildOfClass("PlayerGui")
	for _, layer in if gui then gui:GetChildren() else {} do
		if layer[INFO].name == "ScreenGui" and layer.Enabled then
			for _, object in layer[CHILDREN] do
				visit(object, whole, nil)
			end
		end
	end
	return panels, buttons, texts
end

local function within(object: any, ancestor: any): boolean
	while object do
		if object == ancestor then
			return true
		end
		object = object[PARENT]
	end
	return false
end

function ScreenCheck.run(client: any): { string }
	local problems, known = {}, {}
	local function report(text: string)
		if not known[text] then
			known[text] = true
			table.insert(problems, text)
		end
	end
	local screen = client.screen
	local safe = screen.safe or WHOLE
	local panels, buttons, texts = gather(client)

	local function edges(item: any, box: Box)
		local out = math.max(-box.x, -box.y, box.x + box.w - screen.width, box.y + box.h - screen.height)
		if out > SLACK then
			report(string.format("cut off by the edge: %s, %d px outside", nameOf(item), math.round(out)))
			return
		end
		if box.w >= screen.width - SLACK then
			return -- a bar from edge to edge is meant to go under the notch
		end
		local notch = math.max(safe.left - box.x, box.x + box.w - (screen.width - safe.right))
		if notch > SLACK then
			report(string.format("under the notch or round corner: %s, %d px", nameOf(item), math.round(notch)))
		end
	end
	for _, item in panels do
		edges(item, item.box)
	end
	for _, item in texts do
		if not item.panel then
			edges(item, item.full)
		end
		if not item.fits then
			report(`text doesn't fit its box: {nameOf(item)}`)
		end
		if item.size < READABLE then
			report(string.format("text only %.1f px high: %s", item.size, nameOf(item)))
		end
		local stands = if outlined(item.object) then nil else contrast(item.object)
		if stands and stands < CONTRAST then
			report(string.format("hardly stands out from its background (%.1f to 1): %s", stands, nameOf(item)))
		end
	end

	for i, a in panels do
		for j = i + 1, #panels do
			local b = panels[j]
			local w, h = overlap(a.seen, b.seen)
			if w > SLACK and h > SLACK then
				report(string.format("panels overlap: %s and %s, %d x %d px", nameOf(a), nameOf(b), w, h))
			end
		end
	end
	for i, a in texts do
		for j = i + 1, #texts do
			local b = texts[j]
			-- Two overlapping panels are one problem, not one for each word. The same words twice are a shadow.
			local reported = a.panel and b.panel and a.panel ~= b.panel
			if not reported and words(a.object) ~= words(b.object) and meet(a.letters, b.letters) then
				report(`writing over writing: {nameOf(a)} and {nameOf(b)}`)
			end
		end
	end

	for control, box in EngineControls(screen, client) do
		local under = {}
		for _, item in buttons do
			if meet(item.seen, box) then
				table.insert(under, item)
			end
		end
		for _, item in texts do
			local inButton = false
			for _, button in buttons do
				inButton = inButton or within(item.object, button.object)
			end
			if not inButton and meet(item.letters, box) then
				table.insert(under, item)
			end
		end
		if #under > 0 then
			local names = {}
			for i, item in under do
				names[i] = nameOf(item)
			end
			report(`under Roblox's {control}: {table.concat(names, ", ")}`)
		end
	end
	for _, item in buttons do
		if screen.touch and math.min(item.box.w, item.box.h) < FINGER then
			report(
				string.format(
					"small for a finger: %s, %d x %d px",
					nameOf(item),
					math.round(item.box.w),
					math.round(item.box.h)
				)
			)
		end
		-- A tile with its key drawn on it is pressed with that key.
		if screen.gamepad and not item.object.Selectable and not item.object:FindFirstChild("Key", true) then
			report(`a gamepad can't reach it (Selectable is off): {nameOf(item)}`)
		end
	end
	table.sort(problems)
	return problems
end

return ScreenCheck
