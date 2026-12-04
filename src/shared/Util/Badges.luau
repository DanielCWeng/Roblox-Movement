--!strict
--[[
	Badges: the pure maths behind the chess-annotation badges (src/client/Effects/Annotations.luau).

	1. Icons. The non-text symbols (star, thumbs-up, tick, book, cross) are polygons in a 0..1 box (y points
	   down). `Badges.spans(name, rows)` rasterises one into horizontal strips, so the client can draw it from
	   plain axis-aligned Frames. No emoji, no uploaded images, no rotated frames: it renders the same on every
	   device. Each layer is either "Symbol" (drawn in the symbol colour) or "Cut" (drawn in the badge colour
	   on top, to carve a gap such as the book's spine or the lines between fingers).

	2. Stacking. `Badges.pickSlot` decides where a new badge goes when another one fired on the same
	   character moments ago, so they stack instead of overlapping.

	Pure module: no Roblox APIs (tested with Lune).
]]

local Badges = {}

export type Point = { number }
export type Layer = { Kind: "Symbol" | "Cut", Poly: { Point } }
export type Span = { Kind: "Symbol" | "Cut", Y0: number, Y1: number, X0: number, X1: number }

local function star(cx: number, cy: number, outer: number, inner: number): { Point }
	local pts = {}
	for i = 0, 9 do
		local a = -math.pi / 2 + i * math.pi / 5
		local r = if i % 2 == 0 then outer else inner
		table.insert(pts, { cx + math.cos(a) * r, cy + math.sin(a) * r })
	end
	return pts
end

-- A straight bar of `width` from (x0, y0) to (x1, y1), as a quad.
local function bar(x0: number, y0: number, x1: number, y1: number, width: number): { Point }
	local dx, dy = x1 - x0, y1 - y0
	local len = math.sqrt(dx * dx + dy * dy)
	local nx, ny = -dy / len * width / 2, dx / len * width / 2
	return { { x0 + nx, y0 + ny }, { x1 + nx, y1 + ny }, { x1 - nx, y1 - ny }, { x0 - nx, y0 - ny } }
end

Badges.Icons = {
	Star = {
		{ Kind = "Symbol", Poly = star(0.5, 0.54, 0.5, 0.2) },
	},
	Tick = {
		{
			Kind = "Symbol",
			Poly = { { 0.04, 0.52 }, { 0.19, 0.37 }, { 0.38, 0.56 }, { 0.8, 0.14 }, { 0.95, 0.29 }, { 0.38, 0.86 } },
		},
	},
	Cross = {
		{ Kind = "Symbol", Poly = bar(0.12, 0.12, 0.88, 0.88, 0.22) },
		{ Kind = "Symbol", Poly = bar(0.88, 0.12, 0.12, 0.88, 0.22) },
	},
	-- An open book: two pages that dip towards the spine, with a gap for the spine and two text lines each.
	Book = {
		{ Kind = "Symbol", Poly = { { 0.02, 0.16 }, { 0.47, 0.26 }, { 0.47, 0.92 }, { 0.02, 0.82 } } },
		{ Kind = "Symbol", Poly = { { 0.53, 0.26 }, { 0.98, 0.16 }, { 0.98, 0.82 }, { 0.53, 0.92 } } },
		{ Kind = "Cut", Poly = bar(0.12, 0.39, 0.39, 0.45, 0.06) },
		{ Kind = "Cut", Poly = bar(0.12, 0.57, 0.39, 0.63, 0.06) },
		{ Kind = "Cut", Poly = bar(0.61, 0.45, 0.88, 0.39, 0.06) },
		{ Kind = "Cut", Poly = bar(0.61, 0.63, 0.88, 0.57, 0.06) },
	},
	-- Thumbs-up: a cuff on the left, a fist with the thumb sticking up, lines between the folded fingers.
	ThumbsUp = {
		{ Kind = "Symbol", Poly = { { 0.03, 0.44 }, { 0.23, 0.44 }, { 0.23, 0.96 }, { 0.03, 0.96 } } },
		{
			Kind = "Symbol",
			Poly = {
				{ 0.29, 0.44 },
				{ 0.42, 0.40 },
				{ 0.47, 0.12 },
				{ 0.52, 0.04 },
				{ 0.6, 0.03 },
				{ 0.66, 0.09 },
				{ 0.66, 0.2 },
				{ 0.62, 0.37 },
				{ 0.9, 0.37 },
				{ 0.97, 0.43 },
				{ 0.97, 0.9 },
				{ 0.91, 0.96 },
				{ 0.29, 0.96 },
			},
		},
		{ Kind = "Cut", Poly = { { 0.62, 0.53 }, { 0.97, 0.53 }, { 0.97, 0.575 }, { 0.62, 0.575 } } },
		{ Kind = "Cut", Poly = { { 0.62, 0.68 }, { 0.97, 0.68 }, { 0.97, 0.725 }, { 0.62, 0.725 } } },
		{ Kind = "Cut", Poly = { { 0.62, 0.83 }, { 0.97, 0.83 }, { 0.97, 0.875 }, { 0.62, 0.875 } } },
	},
}

-- Where a horizontal line at `y` crosses the polygon's edges, sorted left to right.
local function crossings(poly: { Point }, y: number): { number }
	local xs = {}
	local n = #poly
	for i = 1, n do
		local a = poly[i]
		local b = poly[(i % n) + 1]
		local ay, by = a[2], b[2]
		if (ay <= y and by > y) or (by <= y and ay > y) then
			local t = (y - ay) / (by - ay)
			table.insert(xs, a[1] + t * (b[1] - a[1]))
		end
	end
	table.sort(xs)
	return xs
end

-- Rasterise one polygon into horizontal strips (even-odd fill), sampled at each row's centre.
function Badges.rasterize(poly: { Point }, rows: number, kind: ("Symbol" | "Cut")?): { Span }
	local out: { Span } = {}
	local h = 1 / rows
	for r = 0, rows - 1 do
		local y = (r + 0.5) * h
		local xs = crossings(poly, y)
		for i = 1, #xs - 1, 2 do
			local x0, x1 = xs[i], xs[i + 1]
			if x1 - x0 > 1e-6 then
				table.insert(out, { Kind = kind or "Symbol", Y0 = r * h, Y1 = (r + 1) * h, X0 = x0, X1 = x1 })
			end
		end
	end
	-- Merge vertically adjacent strips with the same extent (fewer Frames for straight-sided shapes).
	local merged: { Span } = {}
	for _, s in out do
		local found = false
		for i = #merged, 1, -1 do
			local m = merged[i]
			if math.abs(m.Y1 - s.Y0) < 1e-9 and math.abs(m.X0 - s.X0) < 1e-4 and math.abs(m.X1 - s.X1) < 1e-4 then
				m.Y1 = s.Y1
				found = true
				break
			end
		end
		if not found then
			table.insert(merged, table.clone(s))
		end
	end
	return merged
end

local cache: { [string]: { Span } } = {}

-- Strips for a named icon (symbol layers first, cut layers last so they draw on top). Cached per row count.
function Badges.spans(name: string, rows: number): { Span }
	local key = name .. ":" .. rows
	local hit = cache[key]
	if hit then
		return hit
	end
	local icon = Badges.Icons[name]
	assert(icon, "unknown badge icon " .. name)
	local out: { Span } = {}
	for _, pass in { "Symbol", "Cut" } do
		for _, layer in icon do
			if layer.Kind == pass then
				for _, s in Badges.rasterize(layer.Poly, rows, layer.Kind) do
					table.insert(out, s)
				end
			end
		end
	end
	cache[key] = out
	return out
end

-- Stacking. `live` lists the badges still on this character: { firedAt, slot }.
-- A new badge takes slot 0 unless a badge fired within `window` seconds is still showing; then it takes the lowest
-- slot none of those recent badges use, so two quick badges sit one above the other.
function Badges.pickSlot(live: { { firedAt: number, slot: number } }, now: number, window: number): number
	local used: { [number]: boolean } = {}
	local any = false
	for _, b in live do
		if now - b.firedAt <= window + 1e-9 then
			used[b.slot] = true
			any = true
		end
	end
	if not any then
		return 0
	end
	local slot = 0
	while used[slot] do
		slot += 1
	end
	return slot
end

return Badges
