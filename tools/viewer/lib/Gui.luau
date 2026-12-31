--[[
	Gui: layout of ScreenGui, BillboardGui and SurfaceGui trees, the way the engine does it: UDim2 sizes, anchor
	points, UIScale, padding, list / grid layouts, aspect-ratio and size constraints, AutomaticSize, scaled and
	wrapped text. Layout runs when somebody asks for AbsoluteSize or when a picture is taken, and is cached until a
	GUI property changes.
]]

local roblox = require("@lune/roblox")

local ClassDb = require("./ClassDb")
local Fonts = require("./Fonts")
local Instances = require("./Instances")
local Text = require("./Text")
local Types = require("./Types")

local Gui = {}

local F = Instances.Fields
local PROPS, CHILDREN, PARENT, MACHINE, INFO, DATA = F.props, F.children, F.parent, F.machine, F.info, F.data
local Vector2 = roblox.Vector2

type Box = { x: number, y: number, w: number, h: number }

local function child(self: any, class: string): any
	for _, c in self[CHILDREN] do
		if c[INFO].name == class then
			return c
		end
	end
	return nil
end

local LAYOUTS = { UIListLayout = true, UIGridLayout = true, UITableLayout = true, UIPageLayout = true }

local function isGuiObject(c: any): boolean
	return c[INFO].isA.GuiObject == true
end

local function udim(u: any, parent: number, scale: number): number
	return u.Scale * parent + u.Offset * scale
end

------------------------------------------------------------------------------------------------
-- Sizes
------------------------------------------------------------------------------------------------

local function padding(self: any, w: number, h: number, scale: number): (number, number, number, number)
	local p = child(self, "UIPadding")
	if not p then
		return 0, 0, 0, 0
	end
	return udim(p.PaddingLeft, w, scale),
		udim(p.PaddingTop, h, scale),
		udim(p.PaddingRight, w, scale),
		udim(p.PaddingBottom, h, scale)
end

local function constrain(
	self: any,
	w: number,
	h: number,
	parentW: number,
	parentH: number,
	scale: number
): (number, number)
	local limits = child(self, "UISizeConstraint")
	if limits then
		local lo, hi = limits.MinSize, limits.MaxSize
		w = math.max(math.min(w, hi.X * scale), lo.X * scale)
		h = math.max(math.min(h, hi.Y * scale), lo.Y * scale)
	end
	local aspect = child(self, "UIAspectRatioConstraint")
	if aspect and w > 0 and h > 0 then
		local ratio = aspect.AspectRatio
		if aspect.AspectType.Name == "ScaleWithParentSize" then
			if aspect.DominantAxis.Name == "Width" then
				w = math.min(parentW, parentH * ratio)
				h = w / ratio
			else
				h = math.min(parentH, parentW / ratio)
				w = h * ratio
			end
		elseif w / h > ratio then
			w = h * ratio
		else
			h = w / ratio
		end
	end
	return w, h
end

local function baseSize(self: any, parentW: number, parentH: number, scale: number): (number, number)
	local size = self.Size
	local relative = self.SizeConstraint.Name
	local rw = if relative == "RelativeYY" then parentH else parentW
	local rh = if relative == "RelativeXX" then parentW else parentH
	return udim(size.X, rw, scale), udim(size.Y, rh, scale)
end

local place -- defined below; layout objects and frames place each other

local function textNode(self: any): boolean
	local isA = self[INFO].isA
	return isA.TextLabel == true or isA.TextButton == true or isA.TextBox == true
end

------------------------------------------------------------------------------------------------
-- Layout objects
------------------------------------------------------------------------------------------------

local function ordered(self: any, layout: any): { any }
	local items = {}
	for i, c in self[CHILDREN] do
		if isGuiObject(c) and c.Visible then
			table.insert(items, { c = c, i = i })
		end
	end
	local byName = layout.SortOrder.Name == "Name"
	table.sort(items, function(a, b)
		if byName then
			if a.c.Name ~= b.c.Name then
				return a.c.Name < b.c.Name
			end
		elseif a.c.LayoutOrder ~= b.c.LayoutOrder then
			return a.c.LayoutOrder < b.c.LayoutOrder
		end
		return a.i < b.i
	end)
	local out = {}
	for _, item in items do
		table.insert(out, item.c)
	end
	return out
end

local function alignOffset(kind: string, free: number): number
	if kind == "Center" then
		return free / 2
	elseif kind == "Right" or kind == "Bottom" then
		return free
	end
	return 0
end

-- Size of a GuiObject on its own (constraints, automatic size, text), before anything places it.
local function measure(self: any, parentW: number, parentH: number, scale: number): (number, number, number)
	local own = child(self, "UIScale")
	local inner = scale * (if own then own.Scale else 1)
	local w, h = baseSize(self, parentW, parentH, scale)
	local factor = if own then own.Scale else 1
	w, h = w * factor, h * factor
	local auto = self.AutomaticSize.Name
	w, h = constrain(self, w, h, parentW, parentH, scale)
	if auto ~= "None" then
		local autoX, autoY = auto == "X" or auto == "XY", auto == "Y" or auto == "XY"
		local needW, needH = Gui.contentSize(self, w, h, inner, autoX)
		if autoX then
			w = math.max(w, needW)
		end
		if autoY then
			h = math.max(h, needH)
		end
		w, h = constrain(self, w, h, parentW, parentH, scale)
	end
	return math.max(0, w), math.max(0, h), inner
end

local function listLayout(
	self: any,
	layout: any,
	area: Box,
	scale: number,
	visit: ((any, number, number, number, number, number) -> ())?
): (number, number)
	local horizontal = layout.FillDirection.Name == "Horizontal"
	local gap = udim(layout.Padding, if horizontal then area.w else area.h, scale)
	local items = {}
	for _, c in ordered(self, layout) do
		local w, h, inner = measure(c, area.w, area.h, scale)
		table.insert(items, { c = c, w = w, h = h, inner = inner })
	end
	-- Split into lines when wrapping.
	local lines, line = {}, { items = {}, main = 0, cross = 0 }
	local limit = if horizontal then area.w else area.h
	for _, item in items do
		local main, cross = if horizontal then item.w else item.h, if horizontal then item.h else item.w
		if layout.Wraps and #line.items > 0 and line.main + gap + main > limit + 0.01 then
			table.insert(lines, line)
			line = { items = {}, main = 0, cross = 0 }
		end
		line.main += main + (if #line.items > 0 then gap else 0)
		line.cross = math.max(line.cross, cross)
		table.insert(line.items, item)
	end
	table.insert(lines, line)
	local totalMain, totalCross = 0, 0
	for i, l in lines do
		totalMain = math.max(totalMain, l.main)
		totalCross += l.cross + (if i > 1 then gap else 0)
	end
	if visit then
		local ha, va = layout.HorizontalAlignment.Name, layout.VerticalAlignment.Name
		local mainAlign, crossAlign = if horizontal then ha else va, if horizontal then va else ha
		local crossSpace = if horizontal then area.h else area.w
		local flex = (if horizontal then layout.HorizontalFlex else layout.VerticalFlex).Name
		local cursorCross = alignOffset(crossAlign, crossSpace - totalCross)
		for _, l in lines do
			local free = limit - l.main
			local cursor, between = alignOffset(mainAlign, free), gap
			local count = #l.items
			local grow = 0
			local flexing = {}
			for _, item in l.items do
				local f = child(item.c, "UIFlexItem")
				if (f and f.FlexMode.Name ~= "None" and f.FlexMode.Name ~= "Shrink") or (not f and flex == "Fill") then
					flexing[item] = if f and f.FlexMode.Name == "Custom" then f.GrowRatio else 1
					grow += flexing[item]
				end
			end
			if grow > 0 and free > 0 then
				cursor = 0
				for item, share in flexing do
					if horizontal then
						item.w += free * share / grow
					else
						item.h += free * share / grow
					end
				end
			elseif free > 0 and flex == "SpaceBetween" and count > 1 then
				cursor, between = 0, gap + free / (count - 1)
			elseif free > 0 and flex == "SpaceAround" and count > 0 then
				cursor, between = free / count / 2, gap + free / count
			elseif free > 0 and flex == "SpaceEvenly" and count > 0 then
				cursor, between = free / (count + 1), gap + free / (count + 1)
			end
			for _, item in l.items do
				local cross = if horizontal then item.h else item.w
				local lineAlign = layout.ItemLineAlignment.Name
				local offset = if lineAlign == "Automatic"
					then alignOffset(crossAlign, l.cross - cross)
					elseif lineAlign == "Center" then (l.cross - cross) / 2
					elseif lineAlign == "End" then l.cross - cross
					else 0
				if lineAlign == "Stretch" then
					if horizontal then
						item.h = l.cross
					else
						item.w = l.cross
					end
				end
				if horizontal then
					visit(item.c, area.x + cursor, area.y + cursorCross + offset, item.w, item.h, item.inner)
					cursor += item.w + between
				else
					visit(item.c, area.x + cursorCross + offset, area.y + cursor, item.w, item.h, item.inner)
					cursor += item.h + between
				end
			end
			cursorCross += l.cross + gap
		end
	end
	if horizontal then
		return totalMain, totalCross
	end
	return totalCross, totalMain
end

local function gridLayout(
	self: any,
	layout: any,
	area: Box,
	scale: number,
	visit: ((any, number, number, number, number, number) -> ())?
): (number, number)
	local cw, ch = udim(layout.CellSize.X, area.w, scale), udim(layout.CellSize.Y, area.h, scale)
	local aspect = child(layout, "UIAspectRatioConstraint")
	if aspect then
		if cw / math.max(ch, 1e-6) > aspect.AspectRatio then
			cw = ch * aspect.AspectRatio
		else
			ch = cw / aspect.AspectRatio
		end
	end
	local gx, gy = udim(layout.CellPadding.X, area.w, scale), udim(layout.CellPadding.Y, area.h, scale)
	local items = ordered(self, layout)
	local horizontal = layout.FillDirection.Name == "Horizontal"
	local space, cell, gap =
		if horizontal then area.w else area.h, if horizontal then cw else ch, if horizontal then gx else gy
	local perLine = math.max(1, math.floor((space + gap + 0.01) / math.max(cell + gap, 1e-6)))
	if layout.FillDirectionMaxCells > 0 then
		perLine = math.min(perLine, layout.FillDirectionMaxCells)
	end
	local lines = math.ceil(#items / perLine)
	local used = math.min(perLine, math.max(#items, 1))
	local columns, rows = if horizontal then used else lines, if horizontal then lines else used
	local w, h = columns * cw + math.max(0, columns - 1) * gx, rows * ch + math.max(0, rows - 1) * gy
	if visit then
		local ox = alignOffset(layout.HorizontalAlignment.Name, area.w - w)
		local oy = alignOffset(layout.VerticalAlignment.Name, area.h - h)
		local corner = layout.StartCorner.Name
		for i, c in items do
			local major, minor = (i - 1) % perLine, (i - 1) // perLine
			local col, row = if horizontal then major else minor, if horizontal then minor else major
			if string.find(corner, "Right") then
				col = columns - 1 - col
			end
			if string.find(corner, "Bottom") then
				row = rows - 1 - row
			end
			local own = child(c, "UIScale")
			local iw, ih = constrain(c, cw, ch, area.w, area.h, scale)
			visit(
				c,
				area.x + ox + col * (cw + gx) + (cw - iw) / 2,
				area.y + oy + row * (ch + gy) + (ch - ih) / 2,
				iw,
				ih,
				scale * (if own then own.Scale else 1)
			)
		end
	end
	return w, h
end

local function findLayout(self: any): any
	for _, c in self[CHILDREN] do
		if LAYOUTS[c[INFO].name] then
			return c
		end
	end
	return nil
end

local function runLayout(self: any, layout: any, area: Box, scale: number, visit: any): (number, number)
	local class = layout[INFO].name
	if class == "UIGridLayout" then
		return gridLayout(self, layout, area, scale, visit)
	elseif class == "UIPageLayout" then
		for i, c in ordered(self, layout) do
			local w, h, inner = measure(c, area.w, area.h, scale)
			local current = layout.CurrentPage
			if visit then
				visit(
					c,
					area.x + (if c == current or (current == nil and i == 1) then 0 else area.w * 4),
					area.y,
					w,
					h,
					inner
				)
			end
		end
		return area.w, area.h
	elseif class == "UITableLayout" then
		self[MACHINE].world:unmodelled("UITableLayout (laid out as a list)")
		return 0, 0
	end
	return listLayout(self, layout, area, scale, visit)
end

-- Space the contents need, including padding. Used by AutomaticSize and AutomaticCanvasSize.
function Gui.contentSize(self: any, w: number, h: number, scale: number, freeWidth: boolean): (number, number)
	local l, t, r, b = padding(self, w, h, scale)
	local needW, needH = 0, 0
	if textNode(self) then
		local wrapAt = if freeWidth then math.huge else math.max(0, w - l - r)
		local limit = child(self, "UISizeConstraint")
		if freeWidth and limit then
			wrapAt = limit.MaxSize.X * scale - l - r
		end
		local laid = Text.layout(self, wrapAt, math.huge, scale)
		needW, needH = laid.width, laid.height
	end
	local layout = findLayout(self)
	local area = { x = 0, y = 0, w = w - l - r, h = h - t - b }
	if layout then
		local lw, lh = runLayout(self, layout, area, scale, nil)
		needW, needH = math.max(needW, lw), math.max(needH, lh)
	else
		for _, c in self[CHILDREN] do
			if isGuiObject(c) and c.Visible then
				local cw, ch = measure(c, area.w, area.h, scale)
				local p, a = c.Position, c.AnchorPoint
				needW = math.max(needW, udim(p.X, area.w, scale) - a.X * cw + cw)
				needH = math.max(needH, udim(p.Y, area.h, scale) - a.Y * ch + ch)
			end
		end
	end
	return needW + l + r, needH + t + b
end

------------------------------------------------------------------------------------------------
-- Placement
------------------------------------------------------------------------------------------------

place = function(result: any, self: any, x: number, y: number, w: number, h: number, scale: number)
	local node: any = { x = x, y = y, w = w, h = h, scale = scale }
	result[self] = node
	local l, t, r, b = padding(self, w, h, scale)
	local area = { x = x + l, y = y + t, w = w - l - r, h = h - t - b }
	node.inner = area
	if self[INFO].isA.ScrollingFrame then
		-- Children live on the canvas, scrolled by CanvasPosition.
		local canvas = self.CanvasSize
		local bar = self.ScrollBarThickness * scale
		local cw, ch = udim(canvas.X, w, scale), udim(canvas.Y, h, scale)
		local auto = self.AutomaticCanvasSize.Name
		if auto ~= "None" then
			local needW, needH = Gui.contentSize(self, w - bar, h, scale, auto ~= "Y")
			if auto == "Y" or auto == "XY" then
				ch = math.max(ch, needH)
			end
			if auto == "X" or auto == "XY" then
				cw = math.max(cw, needW)
			end
		end
		node.canvas = { w = math.max(cw, w), h = math.max(ch, h), needsY = ch > h + 0.5, needsX = cw > w + 0.5 }
		local insetY = if node.canvas.needsY and self.VerticalScrollBarInset.Name ~= "None" then bar else 0
		local scroll = self.CanvasPosition
		local maxY, maxX = math.max(0, node.canvas.h - h), math.max(0, node.canvas.w - w)
		local sx, sy = math.clamp(scroll.X, 0, maxX), math.clamp(scroll.Y, 0, maxY)
		area = { x = x + l - sx, y = y + t - sy, w = math.max(cw, w) - insetY - l - r, h = math.max(ch, h) - t - b }
	end
	local layout = findLayout(self)
	if layout then
		local lw, lh = runLayout(self, layout, area, scale, function(c, cx, cy, cw, ch, inner)
			place(result, c, cx, cy, cw, ch, inner)
		end)
		result[layout] = { content = Vector2.new(lw, lh) }
	else
		for _, c in self[CHILDREN] do
			if isGuiObject(c) then
				local cw, ch, inner = measure(c, area.w, area.h, scale)
				local p, a = c.Position, c.AnchorPoint
				place(
					result,
					c,
					area.x + udim(p.X, area.w, scale) - a.X * cw,
					area.y + udim(p.Y, area.h, scale) - a.Y * ch,
					cw,
					ch,
					inner
				)
			elseif c[INFO].name == "Folder" or c[INFO].name == "Configuration" then
				-- Folders group objects without taking part in layout.
				for _, g in c[CHILDREN] do
					if isGuiObject(g) then
						local cw, ch, inner = measure(g, area.w, area.h, scale)
						local p, a = g.Position, g.AnchorPoint
						place(
							result,
							g,
							area.x + udim(p.X, area.w, scale) - a.X * cw,
							area.y + udim(p.Y, area.h, scale) - a.Y * ch,
							cw,
							ch,
							inner
						)
					end
				end
			end
		end
	end
end

-- Lays out a layer (ScreenGui, BillboardGui, SurfaceGui) of the given pixel size. Returns object -> node.
function Gui.layoutLayer(layer: any, x: number, y: number, w: number, h: number): any
	local result = {}
	local own = child(layer, "UIScale")
	local l, t, r, b = padding(layer, w, h, 1)
	local scale = if own then own.Scale else 1
	local area = { x = x + l, y = y + t, w = w - l - r, h = h - t - b }
	result[layer] = { x = x, y = y, w = w, h = h, scale = scale, inner = area }
	local layout = findLayout(layer)
	if layout then
		local lw, lh = runLayout(layer, layout, area, scale, function(c, cx, cy, cw, ch, inner)
			place(result, c, cx, cy, cw, ch, inner)
		end)
		result[layout] = { content = Vector2.new(lw, lh) }
	else
		local function each(parent: any)
			for _, c in parent[CHILDREN] do
				if isGuiObject(c) then
					local cw, ch, inner = measure(c, area.w, area.h, scale)
					local p, a = c.Position, c.AnchorPoint
					place(
						result,
						c,
						area.x + udim(p.X, area.w, scale) - a.X * cw,
						area.y + udim(p.Y, area.h, scale) - a.Y * ch,
						cw,
						ch,
						inner
					)
				elseif c[INFO].name == "Folder" then
					each(c)
				end
			end
		end
		each(layer)
	end
	return result
end

-- The screen area of a ScreenGui, relative to the top-left corner of the screen.
function Gui.screenArea(layer: any): Box
	local screen = layer[MACHINE].screen
	local safe = screen.safe or { left = 0, right = 0, top = 0, bottom = 0 }
	local insets = layer.ScreenInsets.Name
	if layer.IgnoreGuiInset or insets == "None" then
		return { x = 0, y = 0, w = screen.width, h = screen.height }
	elseif insets == "DeviceSafeInsets" then
		return {
			x = safe.left,
			y = safe.top,
			w = screen.width - safe.left - safe.right,
			h = screen.height - safe.top - safe.bottom,
		}
	end
	local top = math.max(screen.topInset, safe.top)
	return { x = safe.left, y = top, w = screen.width - safe.left - safe.right, h = screen.height - top - safe.bottom }
end

local function layerOf(self: any): any
	local node = self
	while node do
		if node[INFO].isA.LayerCollector then
			return node
		end
		node = node[PARENT]
	end
	return nil
end

-- Layout of the layer an object is in, cached until some GUI property changes.
local function nodeOf(self: any): any
	local layer = layerOf(self)
	if not layer then
		return nil
	end
	local machine = self[MACHINE]
	layer[DATA] = layer[DATA] or {}
	local cache = layer[DATA].layout
	if not cache or cache.version ~= machine.guiVersion then
		local area
		if layer[INFO].name == "ScreenGui" then
			area = Gui.screenArea(layer)
		elseif layer[INFO].name == "SurfaceGui" then
			local w, h = Gui.surfaceSize(layer)
			area = { x = 0, y = 0, w = w, h = h }
		else
			local size = layer.Size
			area = { x = 0, y = 0, w = size.X.Offset + size.X.Scale * 50, h = size.Y.Offset + size.Y.Scale * 50 }
		end
		cache = {
			version = machine.guiVersion,
			nodes = Gui.layoutLayer(layer, area.x, area.y, area.w, area.h),
			area = area,
		}
		layer[DATA].layout = cache
	end
	return cache.nodes[self], cache.area
end
Gui.nodeOf = nodeOf

-- Canvas size of a SurfaceGui in pixels, from the face it covers.
function Gui.surfaceSize(layer: any): (number, number)
	local part = layer.Adornee or layer[PARENT]
	if layer.SizingMode.Name == "FixedSize" or not part or not Instances.isA(part, "BasePart") then
		return layer.CanvasSize.X, layer.CanvasSize.Y
	end
	local size, face = part.Size, layer.Face.Name
	local ppu = layer.PixelsPerStud
	if face == "Front" or face == "Back" then
		return size.X * ppu, size.Y * ppu
	elseif face == "Left" or face == "Right" then
		return size.Z * ppu, size.Y * ppu
	end
	return size.X * ppu, size.Z * ppu
end

-- The middle of an object, in the screen coordinates input uses.
function Gui.centerOf(self: any): any
	local n = nodeOf(self)
	return Vector2.new(n.x + n.w / 2, n.y + n.h / 2)
end

-- The topmost visible GuiButton under a screen position.
function Gui.buttonAt(machine: any, position: any): any
	local gui = machine.player and machine.player:FindFirstChildOfClass("PlayerGui")
	if not gui then
		return nil
	end
	local best, bestRank = nil, -math.huge
	for order, layer in gui[CHILDREN] do
		if layer[INFO].name == "ScreenGui" and layer.Enabled then
			local rank = 0
			Instances.eachDescendant(layer, function(c)
				rank += 1
				if c[INFO].isA.GuiButton and c.Visible and c.Active ~= false then
					local shown = true
					local node = c[PARENT]
					while node and node ~= layer do
						if isGuiObject(node) and not node.Visible then
							shown = false
						end
						node = node[PARENT]
					end
					local n = nodeOf(c)
					local total = layer.DisplayOrder * 1e6 + order * 1e4 + c.ZIndex * 100 + rank * 0.001
					if
						shown
						and n
						and position.X >= n.x
						and position.X <= n.x + n.w
						and position.Y >= n.y
						and position.Y <= n.y + n.h
						and total > bestRank
					then
						best, bestRank = c, total
					end
				end
			end)
		end
	end
	return best
end

------------------------------------------------------------------------------------------------
-- Properties
------------------------------------------------------------------------------------------------

ClassDb.getter("GuiBase2d", "AbsoluteSize", function(self)
	local n = nodeOf(self)
	return if n then Vector2.new(n.w, n.h) else Vector2.zero
end)
ClassDb.getter("GuiBase2d", "AbsolutePosition", function(self)
	local n = nodeOf(self)
	if not n then
		return Vector2.zero
	end
	local layer = layerOf(self)
	-- Screen positions are measured from below the top bar.
	local top = if layer[INFO].name == "ScreenGui" then self[MACHINE].screen.topInset else 0
	return Vector2.new(n.x, n.y - top)
end)
ClassDb.getter("GuiBase2d", "AbsoluteRotation", function(self)
	local total, node = 0, self
	while node and isGuiObject(node) do
		total += node.Rotation
		node = node[PARENT]
	end
	return total
end)
for _, class in { "UIListLayout", "UIGridLayout", "UIPageLayout", "UITableLayout" } do
	ClassDb.getter(class, "AbsoluteContentSize", function(self)
		local n = nodeOf(self)
		return if n and n.content then n.content else Vector2.zero
	end)
end
ClassDb.getter("UIGridLayout", "AbsoluteCellCount", function(self)
	return Vector2.new(#ordered(self[PARENT], self), 1)
end)
ClassDb.getter("ScrollingFrame", "AbsoluteCanvasSize", function(self)
	local n = nodeOf(self)
	return if n then Vector2.new(n.canvas.w, n.canvas.h) else Vector2.zero
end)
ClassDb.getter("ScrollingFrame", "AbsoluteWindowSize", function(self)
	local n = nodeOf(self)
	return if n then Vector2.new(n.w, n.h) else Vector2.zero
end)

local function laidText(self: any): any
	local n = nodeOf(self)
	if n then
		return Text.layout(self, n.inner.w, n.inner.h, n.scale)
	end
	return Text.layout(self, math.huge, math.huge, 1)
end

for _, class in { "TextLabel", "TextButton", "TextBox" } do
	ClassDb.getter(class, "TextBounds", function(self)
		local laid = laidText(self)
		return Vector2.new(laid.width, laid.height)
	end)
	ClassDb.getter(class, "TextFits", function(self)
		local laid, n = laidText(self), nodeOf(self)
		return n == nil or (laid.width <= n.inner.w + 0.5 and laid.height <= n.inner.h + 0.5)
	end)
	ClassDb.getter(class, "ContentText", function(self)
		return Text.plain(self)
	end)
	ClassDb.setter(class, "Font", function(self, font)
		self[PROPS].FontFace = nil
		Instances.store(self, "Font", font)
	end)
	-- As in the engine: scaled text always wraps, and whoever turns wrapping off turns scaling off with it.
	ClassDb.onChange(class, "TextScaled", function(self, scaled)
		if scaled then
			self.TextWrapped = true
		end
	end)
	ClassDb.onChange(class, "TextWrapped", function(self, wrapped)
		if not wrapped then
			self.TextScaled = false
		end
	end)
	ClassDb.onChange(class, "FontFace", function(self)
		self[PROPS].Font = nil
	end)
	ClassDb.getter(class, "FontFace", function(self)
		return self[PROPS].FontFace or (roblox :: any).Font.fromEnum(self.Font)
	end)
end
ClassDb.methods("TextBox", {
	CaptureFocus = function(self)
		Instances.fire(self, "Focused")
	end,
	ReleaseFocus = function(self, submitted)
		Instances.fire(self, "FocusLost", submitted == true)
	end,
	IsFocused = function()
		return false
	end,
})

local Easing = roblox.Enum
local function tweenGui(self: any, goals: any, direction: any, style: any, time: number?, callback: any): boolean
	local machine = self[MACHINE]
	local info =
		Types.TweenInfo.new(time or 1, style or Easing.EasingStyle.Quad, direction or Easing.EasingDirection.Out)
	local tween = machine:service("TweenService"):Create(self, info, goals)
	if callback then
		tween.Completed:Connect(callback)
	end
	tween:Play()
	return true
end
ClassDb.methods("GuiObject", {
	TweenPosition = function(self, to, direction, style, time, override, callback)
		return tweenGui(self, { Position = to }, direction, style, time, callback)
	end,
	TweenSize = function(self, to, direction, style, time, override, callback)
		return tweenGui(self, { Size = to }, direction, style, time, callback)
	end,
	TweenSizeAndPosition = function(self, size, position, direction, style, time, override, callback)
		return tweenGui(self, { Size = size, Position = position }, direction, style, time, callback)
	end,
})
ClassDb.methods("BasePlayerGui", {
	GetGuiObjectsAtPosition = function()
		return {}
	end,
})
ClassDb.methods("UIPageLayout", {
	JumpTo = function(self, page)
		self.CurrentPage = page
	end,
	JumpToIndex = function(self, index)
		self.CurrentPage = ordered(self[PARENT], self)[index + 1]
	end,
	Next = function(self)
		local pages = ordered(self[PARENT], self)
		local i = table.find(pages, self.CurrentPage) or 1
		self.CurrentPage = pages[math.min(#pages, i + 1)]
	end,
	Previous = function(self)
		local pages = ordered(self[PARENT], self)
		local i = table.find(pages, self.CurrentPage) or 1
		self.CurrentPage = pages[math.max(1, i - 1)]
	end,
})
ClassDb.methods("TextService", {
	GetTextSize = function(_, text, size, font, frame)
		local laid = Text.measure(text, Fonts.fromEnum(font), size, frame.X)
		return Vector2.new(math.ceil(laid.width), math.ceil(laid.height))
	end,
	GetTextBoundsAsync = function(_, params)
		local laid = Text.measure(
			params.Text,
			Fonts.fromFace(params.Font),
			params.Size,
			if params.Width > 0 then params.Width else math.huge
		)
		return Vector2.new(math.ceil(laid.width), math.ceil(laid.height))
	end,
})

return Gui
