--[[
	Text: turns a text object into positioned runs of glyphs: rich text, wrapping, TextScaled, alignment, truncation.
	TextSize is the height of a line, so a font's em is TextSize / (ascent + descent).
]]

local Fonts = require("./Fonts")
local Instances = require("./Instances")
local roblox = require("@lune/roblox")

local Text = {}

local F = Instances.Fields
local CHILDREN, INFO = F.children, F.info

export type Run = {
	text: string,
	font: string,
	size: number,
	color: any?,
	alpha: number?,
	stroke: any?,
	underline: boolean?,
	strike: boolean?,
}

local ENTITIES = { lt = "<", gt = ">", amp = "&", quot = '"', apos = "'" }

local function parseColor(text: string): any
	local r, g, b = string.match(text, "rgb%(%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*%)")
	if r then
		return roblox.Color3.fromRGB(tonumber(r) :: number, tonumber(g) :: number, tonumber(b) :: number)
	end
	local hex = string.match(text, "#?(%x%x%x%x%x%x)")
	return if hex then roblox.Color3.fromHex(hex) else nil
end

-- Splits rich text into runs. Unknown tags are dropped; broken markup is shown as typed, as in the engine.
local function parseRich(source: string, base: Run): { Run }?
	local runs: { Run } = {}
	local stack = { base }
	local bold = { false }
	local open: { string } = {}
	local upper = 0
	local i = 1
	while i <= #source do
		local s = string.find(source, "<", i, true)
		local chunk = string.sub(source, i, (s or #source + 1) - 1)
		if #chunk > 0 then
			chunk = string.gsub(chunk, "&(%a+);", ENTITIES)
			if upper > 0 then
				chunk = string.upper(chunk)
			end
			local run = table.clone(stack[#stack])
			run.text = chunk
			table.insert(runs, run)
		end
		if not s then
			break
		end
		local e = string.find(source, ">", s, true)
		if not e then
			return nil
		end
		local tag = string.sub(source, s + 1, e - 1)
		i = e + 1
		if string.sub(tag, 1, 3) == "!--" then
			continue
		end
		local closing = string.match(tag, "^/%s*(%w+)")
		if closing then
			if open[#open] ~= closing then
				return nil
			end
			table.remove(open)
			table.remove(stack)
			table.remove(bold)
			if closing == "uppercase" or closing == "uc" then
				upper -= 1
			end
			continue
		end
		local name = string.match(tag, "^(%w+)")
		if name == "br" then
			local run = table.clone(stack[#stack])
			run.text = "\n"
			table.insert(runs, run)
			continue
		end
		local attributes: { [string]: string } = {}
		for key, value in string.gmatch(tag, "(%w+)%s*=%s*[\"']([^\"']*)[\"']") do
			attributes[key] = value
		end
		local run = table.clone(stack[#stack])
		local isBold = bold[#bold]
		if name == "b" then
			isBold = true
			run.font = Fonts.fromRich(run.font, {}, true)
		elseif name == "font" then
			run.font = Fonts.fromRich(run.font, attributes, false)
			run.size = if attributes.size
				then (tonumber(attributes.size) or run.size) * (base :: any).scale
				else run.size
			run.color = if attributes.color then parseColor(attributes.color) or run.color else run.color
			run.alpha = if attributes.transparency then 1 - (tonumber(attributes.transparency) or 0) else run.alpha
		elseif name == "stroke" then
			run.stroke = {
				color = if attributes.color then parseColor(attributes.color) else roblox.Color3.new(),
				width = (tonumber(attributes.thickness) or 1) * (base :: any).scale,
				alpha = 1 - (tonumber(attributes.transparency) or 0),
			}
		elseif name == "u" then
			run.underline = true
		elseif name == "s" then
			run.strike = true
		elseif name == "uppercase" or name == "uc" then
			upper += 1
		end
		table.insert(open, name or "")
		table.insert(stack, run)
		table.insert(bold, isBold)
	end
	return if #open == 0 then runs else nil
end

local function fontOf(self: any): string
	local face = self[F.props].FontFace
	return if face then Fonts.fromFace(face) else Fonts.fromEnum(self.Font)
end

local function shownText(self: any): string
	if self[INFO].name == "TextBox" and self.Text == "" then
		return self.PlaceholderText
	end
	return self.Text
end

local function runsOf(self: any, size: number, scale: number): { Run }
	local base = { text = "", font = fontOf(self), size = size, scale = scale } :: any
	local text = shownText(self)
	if self.RichText then
		local runs = parseRich(text, base)
		if runs then
			return runs
		end
	end
	base.text = text
	return { base }
end

function Text.plain(self: any): string
	local out = {}
	for _, run in runsOf(self, 10, 1) do
		table.insert(out, run.text)
	end
	return table.concat(out)
end

type Line = { runs: { any }, width: number, height: number }

-- Breaks runs into lines no wider than `limit`.
local function wrap(runs: { Run }, limit: number, wrapped: boolean): { Line }
	local lines: { Line } = {}
	local line: Line = { runs = {}, width = 0, height = 0 }
	local function newLine(height: number)
		if line.height == 0 then
			line.height = height
		end
		table.insert(lines, line)
		line = { runs = {}, width = 0, height = 0 }
	end
	local function put(run: Run, text: string, width: number)
		local last = line.runs[#line.runs]
		if last and last.run == run then
			last.text ..= text
			last.width += width
		else
			table.insert(line.runs, { run = run, text = text, width = width })
		end
		line.width += width
		line.height = math.max(line.height, run.size)
	end
	for _, run in runs do
		local parts = string.split(run.text, "\n")
		for p, paragraph in parts do
			if p > 1 then
				newLine(run.size)
			end
			for word in string.gmatch(paragraph, "%s*%S*") do
				if word ~= "" then
					local width = Fonts.width(run.font, run.size, word)
					local bare = string.match(word, "^%s*(.-)$") :: string
					if wrapped and line.width > 0 and line.width + width > limit + 0.01 then
						newLine(run.size)
						word, width = bare, Fonts.width(run.font, run.size, bare)
					end
					if wrapped and width > limit + 0.01 and #bare > 1 then
						-- One word wider than the box: break it between letters.
						for _, code in utf8.codes(word) do
							local letter = utf8.char(code)
							local lw = Fonts.width(run.font, run.size, letter)
							if line.width > 0 and line.width + lw > limit + 0.01 then
								newLine(run.size)
							end
							put(run, letter, lw)
						end
					else
						put(run, word, width)
					end
				end
			end
			if paragraph == "" and #parts == 1 then
				line.height = math.max(line.height, run.size)
			end
		end
	end
	newLine(if runs[#runs] then runs[#runs].size else 0)
	return lines
end

local function total(lines: { Line }, lineHeight: number): (number, number)
	local w, h = 0, 0
	for _, l in lines do
		w = math.max(w, l.width)
		h += l.height * lineHeight
	end
	return w, h
end

local function truncate(line: Line, limit: number)
	local dots = "..."
	while line.width > limit and #line.runs > 0 do
		local last = line.runs[#line.runs]
		local ends = utf8.offset(last.text, -1)
		last.text = string.sub(last.text, 1, (ends or 1) - 1)
		local width = Fonts.width(last.run.font, last.run.size, last.text .. dots)
		line.width += width - last.width
		last.width = width
		if last.text == "" and #line.runs > 1 then
			table.remove(line.runs)
		elseif line.width <= limit or last.text == "" then
			last.text ..= dots
			break
		end
	end
end

function Text.layout(self: any, w: number, h: number, scale: number): any
	local lineHeight = self.LineHeight
	local lines, size
	local cut = false -- something was left out
	if self.TextScaled then
		local top, low = 100 * math.max(1, scale), 1
		for _, c in self[CHILDREN] do
			if c[INFO].name == "UITextSizeConstraint" then
				top, low = c.MaxTextSize * scale, c.MinTextSize * scale
			end
		end
		-- Largest whole size whose wrapped text fits the box; words are never broken to make it fit.
		local a, b = math.max(1, math.floor(low)), math.max(1, math.floor(math.min(top, h)))
		local function fits(s: number): boolean
			local runs = runsOf(self, s, scale)
			for _, run in runs do
				for word in string.gmatch(run.text, "%S+") do
					if Fonts.width(run.font, run.size, word) > w then
						return false
					end
				end
			end
			local tw, th = total(wrap(runs, w, true), lineHeight)
			return tw <= w + 0.01 and th <= h + 0.01
		end
		while a < b do
			local mid = (a + b + 1) // 2
			if fits(mid) then
				a = mid
			else
				b = mid - 1
			end
		end
		size = a
		lines = wrap(runsOf(self, size, scale), w, true)
	else
		size = self.TextSize * scale
		lines = wrap(runsOf(self, size, scale), w, self.TextWrapped)
		if self.TextTruncate.Name ~= "None" and w < math.huge then
			-- Of wrapped text only the lines stay that there is height for.
			local high = 0
			for i, l in lines do
				high += l.height * lineHeight
				if i > 1 and high > h + 0.5 then
					local last = lines[i - 1]
					local run = last.runs[#last.runs]
					if run then
						run.text ..= " ..."
						run.width = Fonts.width(run.run.font, run.run.size, run.text)
						last.width = 0
						for _, piece in last.runs do
							last.width += piece.width
						end
					end
					for k = #lines, i, -1 do
						table.remove(lines, k)
					end
					cut = true
					break
				end
			end
			for _, l in lines do
				if l.width > w then
					truncate(l, w)
					cut = true
				end
			end
		end
	end
	local tw, th = total(lines, lineHeight)
	return { lines = lines, width = tw, height = th, size = size, lineHeight = lineHeight, cut = cut }
end

function Text.measure(text: string, font: string, size: number, width: number): any
	local lines = wrap({ { text = text, font = font, size = size } }, width, true)
	local w, h = total(lines, 1)
	return { width = w, height = h }
end

return Text
