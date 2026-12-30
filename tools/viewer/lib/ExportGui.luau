--[[
	ExportGui: turns a laid-out GUI layer into a list of drawing operations for the renderer: boxes, strokes,
	pictures, text, nested viewports. Follows the engine's drawing order (ZIndex with ZIndexBehavior), clipping,
	rotation, gradients and canvas groups.
]]

local roblox = require("@lune/roblox")

local Fonts = require("./Fonts")
local Gui = require("./Gui")
local Instances = require("./Instances")
local Numbers = require("./Numbers")
local Text = require("./Text")

local ExportGui = {}

local F = Instances.Fields
local CHILDREN, INFO = F.children, F.info
local round = Numbers.round

type Matrix = { number } -- a, b, c, d, e, f: x' = a x + c y + e, y' = b x + d y + f

local function multiply(m: Matrix, n: Matrix): Matrix
	return {
		m[1] * n[1] + m[3] * n[2],
		m[2] * n[1] + m[4] * n[2],
		m[1] * n[3] + m[3] * n[4],
		m[2] * n[3] + m[4] * n[4],
		m[1] * n[5] + m[3] * n[6] + m[5],
		m[2] * n[5] + m[4] * n[6] + m[6],
	}
end

local function turnAbout(x: number, y: number, degrees: number): Matrix
	local c, s = math.cos(math.rad(degrees)), math.sin(math.rad(degrees))
	return { c, s, -s, c, x - c * x + s * y, y - s * x - c * y }
end

local function find(self: any, class: string): any
	for _, c in self[CHILDREN] do
		if c[INFO].name == class then
			return c
		end
	end
	return nil
end

local function ink(color: any, alpha: number): { number }
	return { round(color.R), round(color.G), round(color.B), round(math.clamp(alpha, 0, 1)) }
end

local function gradientOf(self: any, x: number, y: number, w: number, h: number): any
	local g = find(self, "UIGradient")
	if not g or not g.Enabled then
		return nil
	end
	-- Colour and transparency have their own keypoints; merge them into one list.
	local times = {}
	for _, k in g.Color.Keypoints do
		times[k.Time] = true
	end
	for _, k in g.Transparency.Keypoints do
		times[k.Time] = true
	end
	local order = {}
	for t in times do
		table.insert(order, t)
	end
	table.sort(order)
	local function at(points: any, t: number): any
		for i = 2, #points do
			if t <= points[i].Time then
				local a, b = points[i - 1], points[i]
				local s = if b.Time > a.Time then (t - a.Time) / (b.Time - a.Time) else 1
				return if type(a.Value) == "number" then a.Value + (b.Value - a.Value) * s else a.Value:Lerp(b.Value, s)
			end
		end
		return points[#points].Value
	end
	local stops = {}
	local colors, alphas = g.Color.Keypoints, g.Transparency.Keypoints
	for _, t in order do
		local c = at(colors, t)
		table.insert(stops, { round(t), round(c.R), round(c.G), round(c.B), round(1 - at(alphas, t)) })
	end
	return { x = x, y = y, w = w, h = h, rot = g.Rotation, ox = g.Offset.X, oy = g.Offset.Y, s = stops }
end

local function radii(self: any, w: number, h: number, scale: number): { number }?
	local corner = find(self, "UICorner")
	if not corner then
		return nil
	end
	local r = corner.CornerRadius
	local size = math.max(0, r.Scale * math.min(w, h) + r.Offset * scale)
	return { size, size, size, size }
end

export type Context = {
	ops: { any },
	depth: number?, -- billboards: distance from the camera, for hiding behind solids
	viewport: (any, number, number) -> number?, -- draws a ViewportFrame apart, returns its frame index
	image: (string) -> (), -- told about every picture used
}

type State = { matrix: Matrix?, clip: { number }? }

local function emit(context: Context, state: State, op: any)
	op.m, op.clip, op.z = state.matrix, state.clip, context.depth
	table.insert(context.ops, op)
end

local ALIGN = { Left = 0, Center = 0.5, Right = 1, Top = 0, Bottom = 1 }

local function drawText(context: Context, state: State, self: any, node: any)
	local area = node.inner
	local laid = Text.layout(self, area.w, area.h, node.scale)
	local alpha = 1 - self.TextTransparency
	local color = self.TextColor3
	if self[INFO].name == "TextBox" and self.Text == "" then
		color = self.PlaceholderColor3
	end
	local xAlign, yAlign = ALIGN[self.TextXAlignment.Name], ALIGN[self.TextYAlignment.Name]
	local y = area.y + (area.h - laid.height) * yAlign
	local budget = self.MaxVisibleGraphemes
	local runs, inlineStrokes = {}, {}
	for _, line in laid.lines do
		-- Spaces at the end of a wrapped line do not count towards alignment.
		local x = area.x + (area.w - line.width) * xAlign
		local height = line.height * laid.lineHeight
		for _, piece in line.runs do
			local run = piece.run
			local text = piece.text
			if budget >= 0 then
				local n = utf8.len(text) or #text
				if n > budget then
					text = if budget == 0
						then ""
						else string.sub(text, 1, (utf8.offset(text, budget + 1) or #text + 1) - 1)
				end
				budget = math.max(0, budget - n)
			end
			if text ~= "" then
				local entry = {
					x = round(x),
					w = round(piece.width),
					t = text,
					f = run.font,
					s = round(run.size),
					y = round(
						y
							+ (height - line.height) / 2
							+ Fonts.ascent(run.font) * run.size
							+ (line.height - run.size) * 0.8
					),
					c = ink(run.color or color, alpha * (run.alpha or 1)),
					u = run.underline,
					strike = run.strike,
				}
				table.insert(runs, entry)
				if run.stroke then
					table.insert(inlineStrokes, { runs = { entry }, stroke = run.stroke })
				end
			end
			x += piece.width
		end
		y += height
	end
	if #runs == 0 then
		return
	end
	if self.TextStrokeTransparency < 1 then
		emit(
			context,
			state,
			{
				k = "text",
				runs = runs,
				st = { w = 1, c = ink(self.TextStrokeColor3, (1 - self.TextStrokeTransparency) * alpha) },
			}
		)
		context.ops[#context.ops].only = true
	end
	for _, s in inlineStrokes do
		emit(
			context,
			state,
			{
				k = "text",
				runs = s.runs,
				st = { w = s.stroke.width, c = ink(s.stroke.color or color, s.stroke.alpha * alpha) },
				only = true,
			}
		)
	end
	for _, stroke in self[CHILDREN] do
		if
			stroke[INFO].name == "UIStroke"
			and stroke.Enabled
			and stroke.ApplyStrokeMode.Name == "Contextual"
			and stroke.Transparency < 1
		then
			emit(context, state, {
				k = "text",
				runs = runs,
				only = true,
				st = { w = stroke.Thickness * node.scale, c = ink(stroke.Color, (1 - stroke.Transparency)) },
				g = gradientOf(stroke, node.x, node.y, node.w, node.h),
			})
		end
	end
	if alpha > 0 then
		emit(context, state, { k = "text", runs = runs, g = gradientOf(self, node.x, node.y, node.w, node.h) })
	end
end

local function drawOne(context: Context, state: State, self: any, node: any)
	local class = self[INFO]
	local x0, y0 = node.x, node.y
	local w, h = node.w, node.h
	if not state.matrix then
		-- Unturned boxes sit on whole pixels.
		x0, y0 = math.round(node.x), math.round(node.y)
		w, h = math.round(node.x + node.w) - x0, math.round(node.y + node.h) - y0
	end
	if w <= 0 or h <= 0 then
		return
	end
	local r = radii(self, w, h, node.scale)
	local gradient = gradientOf(self, x0, y0, w, h)
	local solid = 1 - self.BackgroundTransparency
	if solid > 0 and class.name ~= "CanvasGroup" then
		if self.BorderSizePixel > 0 and not r then
			emit(
				context,
				state,
				{
					k = "stroke",
					x = x0,
					y = y0,
					w = w,
					h = h,
					thick = self.BorderSizePixel,
					join = "Miter",
					c = ink(self.BorderColor3, solid),
				}
			)
		end
		emit(
			context,
			state,
			{ k = "rect", x = x0, y = y0, w = w, h = h, r = r, c = ink(self.BackgroundColor3, solid), g = gradient }
		)
	end
	if class.isA.ImageLabel or class.isA.ImageButton then
		if self.Image ~= "" and self.ImageTransparency < 1 then
			context.image(self.Image)
			local scaleType = self.ScaleType.Name
			local op: any = {
				k = "img",
				x = x0,
				y = y0,
				w = w,
				h = h,
				r = r,
				img = self.Image,
				c = ink(self.ImageColor3, 1 - self.ImageTransparency),
				g = gradient,
			}
			local rect = self.ImageRectSize
			if rect.X > 0 and rect.Y > 0 then
				op.rect = { self.ImageRectOffset.X, self.ImageRectOffset.Y, rect.X, rect.Y }
			end
			if scaleType == "Slice" then
				local c = self.SliceCenter
				op.slice, op.sliceScale = { c.Min.X, c.Min.Y, c.Max.X, c.Max.Y }, self.SliceScale * node.scale
			elseif scaleType == "Tile" then
				local t = self.TileSize
				op.tile = {
					math.max(1, t.X.Scale * w + t.X.Offset * node.scale),
					math.max(1, t.Y.Scale * h + t.Y.Offset * node.scale),
				}
			elseif scaleType == "Fit" or scaleType == "Crop" then
				op.fit = scaleType
			end
			emit(context, state, op)
		end
	elseif class.name == "ViewportFrame" then
		local index = context.viewport(self, math.max(1, math.round(w)), math.max(1, math.round(h)))
		if index then
			emit(
				context,
				state,
				{
					k = "view",
					x = x0,
					y = y0,
					w = w,
					h = h,
					r = r,
					frame = index,
					c = ink(self.ImageColor3, 1 - self.ImageTransparency),
				}
			)
		end
	end
	for _, stroke in self[CHILDREN] do
		if stroke[INFO].name == "UIStroke" and stroke.Enabled and stroke.Transparency < 1 then
			local isText = class.isA.TextLabel or class.isA.TextButton or class.isA.TextBox
			if not isText or stroke.ApplyStrokeMode.Name == "Border" then
				local thick = stroke.Thickness * node.scale
				local out = 0
				local place = (stroke :: any).BorderStrokePosition
				if place and place.Name == "Inner" then
					out = -thick
				elseif place and place.Name == "Center" then
					out = -thick / 2
				end
				local rr = r
					and {
						math.max(0, r[1] + out),
						math.max(0, r[2] + out),
						math.max(0, r[3] + out),
						math.max(0, r[4] + out),
					}
				emit(context, state, {
					k = "stroke",
					x = x0 - out,
					y = y0 - out,
					w = w + out * 2,
					h = h + out * 2,
					r = rr,
					thick = thick,
					join = stroke.LineJoinMode.Name,
					c = ink(stroke.Color, 1 - stroke.Transparency),
					g = gradientOf(stroke, x0, y0, w, h),
				})
				if out ~= 0 then
					local op = context.ops[#context.ops]
					op.x, op.y, op.w, op.h = x0 - out, y0 - out, w + 2 * out, h + 2 * out
				end
			end
		end
	end
	if class.isA.TextLabel or class.isA.TextButton or class.isA.TextBox then
		drawText(context, state, self, node)
	end
end

local function drawScrollBars(context: Context, state: State, self: any, node: any)
	local bar = self.ScrollBarThickness * node.scale
	local canvas = node.canvas
	if bar <= 0 or not canvas or not self.ScrollingEnabled then
		return
	end
	local c = ink(self.ScrollBarImageColor3, 1 - self.ScrollBarImageTransparency)
	local round2 = { bar / 2, bar / 2, bar / 2, bar / 2 }
	if canvas.needsY then
		local size = math.max(bar * 2, node.h * node.h / canvas.h)
		local at = math.clamp(self.CanvasPosition.Y / math.max(1, canvas.h - node.h), 0, 1)
		emit(
			context,
			state,
			{
				k = "rect",
				x = node.x + node.w - bar,
				y = node.y + (node.h - size) * at,
				w = bar,
				h = size,
				r = round2,
				c = c,
			}
		)
	end
	if canvas.needsX then
		local size = math.max(bar * 2, node.w * node.w / canvas.w)
		local at = math.clamp(self.CanvasPosition.X / math.max(1, canvas.w - node.w), 0, 1)
		emit(
			context,
			state,
			{
				k = "rect",
				x = node.x + (node.w - size) * at,
				y = node.y + node.h - bar,
				w = size,
				h = bar,
				r = round2,
				c = c,
			}
		)
	end
end

local function clipTo(clip: { number }?, node: any): { number }
	local x0, y0, x1, y1 =
		math.round(node.x), math.round(node.y), math.round(node.x + node.w), math.round(node.y + node.h)
	if clip then
		x0, y0, x1, y1 = math.max(x0, clip[1]), math.max(y0, clip[2]), math.min(x1, clip[3]), math.min(y1, clip[4])
	end
	return { x0, y0, math.max(x0, x1), math.max(y0, y1) }
end

local function guiChildren(self: any, into: { any })
	for _, c in self[CHILDREN] do
		if c[INFO].isA.GuiObject then
			if c.Visible then
				table.insert(into, c)
			end
		elseif c[INFO].name == "Folder" then
			guiChildren(c, into)
		end
	end
end

local function sorted(list: { any }): { any }
	-- table.sort is not stable; ties keep tree order.
	local rank = {}
	for i, c in list do
		rank[c] = i
	end
	table.sort(list, function(a, b)
		local za, zb = a.ZIndex, b.ZIndex
		if za ~= zb then
			return za < zb
		end
		return rank[a] < rank[b]
	end)
	return list
end

-- What a child inherits: its parent's rotation and clipping.
local function stateOf(self: any, node: any, state: State): State
	local matrix = state.matrix
	if self.Rotation % 360 ~= 0 then
		local own = turnAbout(node.x + node.w / 2, node.y + node.h / 2, self.Rotation)
		matrix = if matrix then multiply(matrix, own) else own
	end
	return { matrix = matrix, clip = state.clip }
end

local function inside(self: any, node: any, state: State): State
	-- The engine does not clip inside anything that is turned.
	if self.ClipsDescendants and not state.matrix then
		return { matrix = state.matrix, clip = clipTo(state.clip, node) }
	end
	return state
end

local function drawTree(context: Context, nodes: any, self: any, state: State)
	local node = nodes[self]
	if not node then
		return
	end
	local own = stateOf(self, node, state)
	local group = self[INFO].name == "CanvasGroup"
	if group then
		if self.GroupTransparency >= 1 then
			return
		end
		emit(context, own, { k = "push" })
		local solid = 1 - self.BackgroundTransparency
		if solid > 0 then
			emit(
				context,
				own,
				{ k = "rect", x = node.x, y = node.y, w = node.w, h = node.h, c = ink(self.BackgroundColor3, solid) }
			)
		end
	end
	drawOne(context, own, self, node)
	local children = {}
	guiChildren(self, children)
	local within = inside(self, node, own)
	for _, c in sorted(children) do
		drawTree(context, nodes, c, within)
	end
	if self[INFO].isA.ScrollingFrame then
		drawScrollBars(context, own, self, node)
	end
	if group then
		emit(context, own, {
			k = "pop",
			x = node.x,
			y = node.y,
			w = node.w,
			h = node.h,
			r = radii(self, node.w, node.h, node.scale),
			c = ink(self.GroupColor3, 1 - self.GroupTransparency),
			g = gradientOf(self, node.x, node.y, node.w, node.h),
		})
	end
end

-- Global ZIndex: every object of the layer in one list.
local function drawGlobal(context: Context, nodes: any, layer: any, clip: { number }?)
	local all, states = {}, {}
	local function walk(self: any, state: State)
		local children = {}
		guiChildren(self, children)
		for _, c in children do
			local node = nodes[c]
			if node then
				local own = stateOf(c, node, state)
				states[c] = own
				table.insert(all, c)
				walk(c, inside(c, node, own))
			end
		end
	end
	walk(layer, { clip = clip })
	for _, c in sorted(all) do
		drawOne(context, states[c], c, nodes[c])
		if c[INFO].isA.ScrollingFrame then
			drawScrollBars(context, states[c], c, nodes[c])
		end
	end
end

-- Adds a layer's drawing operations. (x, y, w, h) is where the layer sits on the picture.
function ExportGui.layer(context: Context, layer: any, x: number, y: number, w: number, h: number)
	local nodes = Gui.layoutLayer(layer, x, y, w, h)
	local clip = nil
	if layer[INFO].name ~= "ScreenGui" and layer.ClipsDescendants then
		clip = { math.round(x), math.round(y), math.round(x + w), math.round(y + h) }
	end
	if layer.ZIndexBehavior.Name == "Global" then
		drawGlobal(context, nodes, layer, clip)
	else
		local children = {}
		guiChildren(layer, children)
		for _, c in sorted(children) do
			drawTree(context, nodes, c, { clip = clip })
		end
	end
end

-- Plain drawing for things the engine itself draws over the game (name tags, prompts, touch buttons).
function ExportGui.text(
	context: Context,
	text: string,
	x: number,
	y: number,
	size: number,
	font: string,
	color: any,
	alpha: number,
	stroke: number?
)
	local width = Fonts.width(font, size, text)
	local runs = {
		{
			x = round(x - width / 2),
			y = round(y + size * 0.3),
			w = width,
			t = text,
			f = font,
			s = size,
			c = ink(color, alpha),
		},
	}
	if stroke then
		emit(context, {}, { k = "text", runs = runs, only = true, st = { w = stroke, c = { 0, 0, 0, alpha * 0.6 } } })
	end
	emit(context, {}, { k = "text", runs = runs })
end

function ExportGui.box(
	context: Context,
	x: number,
	y: number,
	w: number,
	h: number,
	radius: number,
	color: any,
	alpha: number,
	ring: number?
)
	local r = { radius, radius, radius, radius }
	if ring then
		emit(context, {}, { k = "stroke", x = x, y = y, w = w, h = h, r = r, thick = ring, c = ink(color, alpha) })
	else
		emit(context, {}, { k = "rect", x = x, y = y, w = w, h = h, r = r, c = ink(color, alpha) })
	end
end

ExportGui.White = roblox.Color3.new(1, 1, 1)

return ExportGui
