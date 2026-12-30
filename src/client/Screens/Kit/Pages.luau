--!strict
--[[
	Pages: the menus, one on top of the other. Only the topmost is drawn; Back shows the one below again.
	A page is a module in Screens with `page`; see PageModule. ScreensSystem hands them over.

	While a page is open the fight buttons are off (Input.hold). It covers the right side only: one can still be hit.
]]

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")

local ClientTypes = require("../../ClientTypes")
local Focus = require("./Focus")
local Input = require("../../Control/Input")
local KeyCap = require("./KeyCap")
local Look = require("./Look")
local Make = require("./Make")
local Motion = require("./Motion")
local Layer = require("./Layer")
local Shape = require("./Shape")
local Sheet = require("./Sheet")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")
local Sounds = require("../../Sound/Sounds")
local Tile = require("./Tile")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")
local Words = require("../Words")
local Write = require("./Write")

export type Page = {
	Name: string,
	Shape: Shape.Shape,
	Maid: ClientTypes.Maid, -- cleaned when the page is closed or drawn again
	Args: any,
	Keep: { [string]: any }, -- survives being drawn again: which tab, which line
	Body: Frame, -- write here
	Width: number, -- of Body, design pixels
	Height: number,
	Root: Frame, -- the whole screen
	main: (Page, props: Tile.Props) -> Tile.Tile, -- the brass button at the bottom right
	redraw: (Page) -> (),
	open: (Page, name: string, args: any?) -> (),
	back: (Page) -> (),
	close: (Page) -> (),
}

export type PageModule = {
	Title: string,
	Button: string?, -- of Control/Input: opens and closes it
	Kind: "Side" | "Middle" | "Whole", -- a panel on the right; or the module draws everything itself: in the middle of the
	-- fight, or instead of it
	Foot: boolean?, -- has a main action, so it needs the line at the bottom even on a phone
	start: (() -> ())?, -- once, when the game starts
	Opened: ((page: Page) -> ())?, -- once, when it comes on the stack
	Closed: (() -> ())?, -- once, when it leaves it
	page: (page: Page) -> (),
}

type Entry = { Name: string, Module: PageModule, Args: any, Keep: { [string]: any } }

local HOLD = "Screens"
local BACK = "ScreensBack"
local ABOVE_EVERYTHING = 4000

local Pages = {
	Changed = Signal.new() :: Signal.Signal<string?>, -- the page on top
}

local modules: { [string]: PageModule } = {}
local stack: { Entry } = {}
local shape: Shape.Shape
local layer: Layer.Layer? = nil
local current: Page? = nil

function Pages.add(name: string, module: PageModule)
	modules[name] = module
end

function Pages.top(): string?
	local entry = stack[#stack]
	return if entry then entry.Name else nil
end

-- "Side", "Middle", "Whole" or nil: how much of the picture is covered.
function Pages.kind(): string?
	local entry = stack[#stack]
	return if entry then entry.Module.Kind else nil
end

local function erase()
	local page, old = current, layer
	current, layer = nil, nil
	if page then
		Focus.release(page.Root)
		page.Maid:Clean()
	end
	if old then
		old.Gui:Destroy()
	end
end

-- The panel at the right: title, close, room for the page, a line for Back and the main action.
local function panel(root: Frame, entry: Entry, isNew: boolean): (Frame, Frame, number, number)
	local narrow = shape.Compact and not shape.Portrait
	local margin = if shape.Compact then Look.MarginCompact else Look.Margin
	local width, height, top
	if shape.Portrait then
		width = if shape.Compact then shape.Width - 2 * margin else math.min(shape.Width - 2 * margin, Look.PanelWidth)
		top = shape.Top + 4
	else
		width = math.min(
			shape.Width * (if narrow then Look.PanelShareCompact else Look.PanelShare) - margin,
			Look.PanelWidth
		)
		top = margin
	end
	height = shape.Height - top - margin - Look.Shadow
	local header = Look.Header
	local foot = if narrow and not entry.Module.Foot then 0 else Look.MainHeight + 16
	local lines = math.floor((height - header - 8) / Look.RuleGap)
	local face, whole = Sheet({
		Name = "Panel",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -margin - Look.Shadow, 0, top),
		Size = UDim2.fromOffset(width, height),
		Parent = root,
	}, { Rules = lines, RulesFrom = header + Look.RuleGap })
	if isNew then
		Motion.enter(whole, if shape.Portrait then 0 else Look.SlideFrom, if shape.Portrait then Look.SlideFrom else 0)
	end

	local hasBack = #stack > 1
	local inHeader = foot == 0 and hasBack
	local side = Look.TileHeight
	if inHeader then
		Tile.new({
			Parent = face,
			Name = "Back",
			Sign = "Back",
			Position = UDim2.fromOffset(4, 2),
			Size = UDim2.fromOffset(side, side),
			OnPress = Pages.back,
		})
	end
	Make("Frame", {
		Name = "HeaderLine",
		Position = UDim2.fromOffset(0, header),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = "Ebony",
		Parent = face,
	})
	Write.line(face, entry.Module.Title, {
		Name = "Title",
		Font = "Display",
		TextSize = Look.Title,
		Position = UDim2.fromOffset(if inHeader then side + 16 else Look.Pad, 6),
		Size = UDim2.new(1, -side - 40 - (if inHeader then side else 0), 0, header - 12),
	})
	Tile.new({
		Parent = face,
		Name = "Close",
		Sign = "Close",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -4, 0, 2),
		Size = UDim2.fromOffset(side, side),
		OnPress = Pages.close,
	})
	if foot > 0 then
		local back = Tile.new({
			Parent = face,
			Text = if hasBack then Words.Back else Words.Close,
			Name = if hasBack then "Back" else "CloseBelow",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 8, 1, -8),
			Size = UDim2.fromOffset(if shape.Compact then 104 else 130, Look.TileHeight),
			OnPress = Pages.back,
		})
		local key = if shape.Gamepad then "B" elseif shape.Touch then "" else Words.Keys.Backspace
		KeyCap.new(key, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(4, 2), Parent = back.Face })
	end
	local pad = if shape.Compact then 8 else Look.Pad
	local body = Make("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(pad, header + 2 + pad / 2),
		Size = UDim2.new(1, -2 * pad, 1, -header - 2 - foot - pad),
		Parent = face,
	})
	local inner = 2 * Look.Line
	return body, face, width - 2 * pad - inner, height - header - 2 - foot - pad - inner
end

local function draw(isNew: boolean)
	local selected = Focus.current()
	erase()
	local entry = stack[#stack]
	if not entry then
		return
	end
	local made = Layer.new(entry.Name, Look.Layers.Page, shape)
	layer = made
	local body, face, width, height = made.Root, made.Root, shape.Width, shape.Height
	if entry.Module.Kind == "Side" then
		body, face, width, height = panel(made.Root, entry, isNew)
	end
	local page: any = {
		Name = entry.Name,
		Shape = shape,
		Maid = Trove.new(),
		Args = entry.Args,
		Keep = entry.Keep,
		Body = body,
		Width = width,
		Height = height,
		Root = made.Root,
	}
	function page.main(_: any, props: Tile.Props): Tile.Tile
		props.Parent = face
		props.Main = true
		props.Name = props.Name or "Main"
		props.AnchorPoint = Vector2.one
		props.Position = UDim2.new(1, -10, 1, -8)
		props.Size = props.Size or UDim2.fromOffset(if shape.Compact then 170 else 210, Look.MainHeight)
		return Tile.new(props)
	end
	function page.redraw(_: any)
		if current == page then
			draw(false)
		end
	end
	function page.open(_: any, name: string, args: any?)
		Pages.open(name, args)
	end
	function page.back(_: any)
		Pages.back()
	end
	function page.close(_: any)
		Pages.close()
	end
	current = page
	if isNew and entry.Module.Opened then
		entry.Module.Opened(page)
	end
	entry.Module.page(page)
	Focus.claim(made.Root, if isNew then entry.Keep.Focus else selected)
end

local function changed(isNew: boolean)
	local isOpen = #stack > 0
	Input.hold(HOLD, isOpen)
	GuiService.TouchControlsEnabled = not isOpen -- the stick lies where Back is
	if isOpen then
		ContextActionService:BindActionAtPriority(BACK, function(_, state)
			if state == Enum.UserInputState.Begin then
				Sounds.play("Press")
				Pages.back()
			end
			return Enum.ContextActionResult.Sink
		end, false, ABOVE_EVERYTHING, Enum.KeyCode.ButtonB, Enum.KeyCode.Backspace)
	else
		ContextActionService:UnbindAction(BACK)
	end
	draw(isNew)
	Pages.Changed:Fire(Pages.top())
end

local function drop()
	local entry = table.remove(stack)
	if entry and entry.Module.Closed then
		entry.Module.Closed()
	end
end

function Pages.open(name: string, args: any?)
	local module = modules[name]
	assert(module, `no page called {name}`)
	-- A page that lies further down comes up instead of a second time.
	for i, entry in stack do
		if entry.Name == name then
			while #stack >= i do
				drop()
			end
			break
		end
	end
	local under = stack[#stack]
	if under then
		under.Keep.Focus = Focus.current()
	end
	table.insert(stack, { Name = name, Module = module, Args = args, Keep = {} })
	changed(true)
end

function Pages.back()
	drop()
	changed(false)
end

function Pages.close()
	if #stack == 0 then
		return
	end
	while #stack > 0 do
		drop()
	end
	changed(false)
end

-- What a key does: opens the page, or puts everything away if a page is there already.
function Pages.toggle(name: string, args: any?)
	local isTop = Pages.top() == name
	Pages.close()
	if not isTop then
		Pages.open(name, args)
	end
end

-- Another screen, another device, other colours.
function Pages.reshape(new: Shape.Shape)
	shape = new
	if #stack > 0 then
		draw(false)
	end
end

return Pages
