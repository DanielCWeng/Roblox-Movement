--!strict
--[[
	Pictures: impact frames. A picture is a sheet of paper before the lens with the figures as ink shapes on it
	and strokes around the point of contact. Everything lies within three studs of the lens, so nothing of the world is in it.
	Whoever has bright flashes, shake or effects turned down gets one soft dark still instead of the whole sequence.
]]

local GuiService = game:GetService("GuiService")

local Canvas = require("./Canvas")
local ClientTypes = require("../ClientTypes")
local Figures = require("./Figures")
local Flicker = require("@game/ReplicatedStorage/Shared/Core/Flicker")
local Screen = require("../Fx/Screen")
local Settings = require("../Modes/Settings")

type Picture = ClientTypes.Picture
type Body = ClientTypes.Body

export type Sheet = {
	-- Shows picture `index` of a sequence, seen through this lens.
	Show: (Sheet, pictures: { Picture }, index: number, u: number, lens: CFrame, fov: number) -> (),
	-- Makes some of the ink for these pictures, a few parts a frame: all of it in the frame of the blow can be felt.
	Ahead: (Sheet, pictures: { Picture }) -> (),
	-- Strokes over the running picture.
	Draw: (
		Sheet,
		drawing: ClientTypes.Drawing,
		at: ClientTypes.Spot?,
		seed: number,
		u: number,
		lens: CFrame,
		fov: number
	) -> (),
	Begin: (Sheet, lens: CFrame, fov: number) -> (),
	Finish: (Sheet) -> (),
}

local BRIGHT = 0.35 -- a paper at least this bright counts as a flash
local FIGURES_AT, FIGURES_DEEP = Canvas.depth(Canvas.BEHIND + 4), 1.08 -- the farthest limb; the edge lies this much deeper
local AROUND = 1.2 -- studs: what a close-up shows around its part
local EDGE = 0.12
local EBONY = Color3.fromRGB(30, 27, 34)

local SECONDS = 0.09 -- five frames of 60: long enough to be seen
local LAST_SECONDS = 0.24 -- the last one stands
local AHEAD_PARTS = 12 -- made in one frame before the first picture
local CREEP = 0.07 -- how much closer the last one comes meanwhile

local Pictures = {}

local function secondsOf(pictures: { Picture }, index: number): number
	return pictures[index].Seconds or (if index == #pictures then LAST_SECONDS else SECONDS)
end

function Pictures.length(pictures: { Picture }): number
	local all = 0
	for i in pictures do
		all += secondsOf(pictures, i)
	end
	return all
end

-- Which one is shown so many seconds after the first began, and how far its time has run.
function Pictures.at(pictures: { Picture }, passed: number): (number, number)
	for i in pictures do
		local long = secondsOf(pictures, i)
		if passed < long or i == #pictures then
			return i, math.clamp(passed / long, 0, 1)
		end
		passed -= long
	end
	return 1, 0
end

function Pictures.isCalm(): boolean
	return not Settings.get("Flashes")
		or Settings.get("Shake") <= 0
		or Settings.get("Effects") == "Low"
		or GuiService.ReducedMotionEnabled
end

local function bright(color: Color3): boolean
	return Flicker.brightness(color.R, color.G, color.B) >= BRIGHT
end

-- The camera of a picture: the shot's own, a little closer or rolled, or one of its own.
function Pictures.view(picture: Picture, u: number, cast: { Body? }, lens: CFrame, fov: number): (CFrame, number)
	local close = picture.Close
	local body = close and cast[close.Of]
	local part = body and body.Model:FindFirstChild((close :: any).Part, true) :: BasePart?
	if close and body and part then
		local front = CFrame.lookAlong(part.Position, body.Root.CFrame.LookVector)
		local eye = front
			* CFrame.Angles(0, -math.rad(close.Side or 0), 0)
			* CFrame.Angles(math.rad(close.Up or 0), 0, 0)
			* CFrame.new(0, 0, -close.Studs)
		return CFrame.lookAt(eye.Position, part.Position) * CFrame.Angles(0, 0, math.rad(close.Roll or 0)), close.Fov
	end
	local tall = math.tan(math.rad(fov / 2)) / ((picture.Zoom or 1) * (1 + CREEP * u))
	return lens * CFrame.Angles(0, 0, math.rad(picture.Roll or 0)), math.deg(math.atan(tall)) * 2
end

-- find: where a spot is in the world now.
function Pictures.sheet(
	cast: { Body? },
	folder: Instance,
	maid: ClientTypes.Maid,
	find: (ClientTypes.Spot?) -> Vector3?
): Sheet
	local canvas, begin, finish = Canvas.new(maid)
	local inks: { [number]: Figures.Figure }, edges: { [number]: Figures.Figure } = {}, {}
	local allowed: { [Picture]: boolean } = {}

	local function figureOf(
		list: { [number]: Figures.Figure },
		index: number,
		body: Body,
		face: boolean
	): Figures.Figure
		local known: Figures.Figure? = list[index]
		if known and known.Body == body then
			return known
		end
		local figure = Figures.new(body, folder, maid, face, true)
		list[index] = figure
		return figure
	end
	local function shownIn(picture: Picture, index: number): boolean
		return not picture.Cast or table.find(picture.Cast, index) ~= nil
	end

	-- In a close-up the lens may stand inside a raised hand: the figures themselves are out of the picture meanwhile.
	local gone: { BasePart } = {}
	local function clearTheWay(yes: boolean)
		if yes and #gone == 0 then
			for _, body in cast :: { [number]: Body } do
				for _, part in body.Model:GetDescendants() do
					if part:IsA("BasePart") and part.LocalTransparencyModifier == 0 then
						part.LocalTransparencyModifier = Figures.Aside
						table.insert(gone, part)
					end
				end
			end
		elseif not yes and #gone > 0 then
			for _, part in gone do
				part.LocalTransparencyModifier = 0
			end
			gone = {}
		end
	end
	maid:Add(function()
		clearTheWay(false)
	end)

	local function hideFigures()
		for _, list in { inks, edges } do
			for _, figure in list do
				Figures.hide(figure)
			end
		end
	end

	-- Where a place of the world lies on the sheet.
	local function onSheet(at: Vector3?, lens: CFrame, fov: number): (number, number)
		if not at then
			return 0, 0
		end
		local p = lens:PointToObjectSpace(at)
		local tall = math.tan(math.rad(fov / 2)) * math.max(0.1, -p.Z)
		return math.clamp(p.X / tall, -2, 2), math.clamp(p.Y / tall, -1.2, 1.2)
	end

	local function drawFigures(picture: Picture, lens: CFrame, ink: Color3, edge: Color3?, eyes: Color3)
		local far, there = 0, {}
		for index, body in cast :: { [number]: Body } do
			if shownIn(picture, index) then
				local figure = figureOf(inks, index, body, true)
				Figures.more(figure, #figure.Missing)
				local depth = Figures.farthest(figure, lens)
				if depth then
					far = math.max(far, depth)
					there[index] = figure
				end
			end
		end
		local close = picture.Close
		local body = close and cast[close.Of]
		local part = body and body.Model:FindFirstChild((close :: any).Part, true) :: BasePart?
		local keep = if close and part then { At = part.Position, Studs = close.Around or AROUND } else nil
		for index, figure in there do
			local share = FIGURES_AT / FIGURES_DEEP / far
			Figures.flat(figure, lens, share, { Body = ink, Mark = eyes, Ink = ink }, nil, nil, keep)
			if edge then
				local outline = figureOf(edges, index, figure.Body, false)
				Figures.more(outline, #outline.Missing)
				Figures.flat(outline, lens, share, { Body = edge }, picture.EdgeWidth or EDGE, FIGURES_DEEP, keep)
			end
		end
	end

	return {
		Begin = function(_, lens, fov)
			begin(lens, fov)
			clearTheWay(false)
			hideFigures()
		end,
		Finish = function()
			finish()
		end,
		Ahead = function(_, pictures)
			if Pictures.isCalm() then
				return
			end
			for _, picture in pictures do
				for index, body in cast :: { [number]: Body } do
					local lists: { { [number]: Figures.Figure } } = if picture.Edge then { inks, edges } else { inks }
					for _, list in lists do
						local figure = figureOf(list, index, body, list == inks)
						if shownIn(picture, index) and #figure.Missing > 0 then
							Figures.more(figure, AHEAD_PARTS)
							return
						end
					end
				end
			end
		end,
		Draw = function(_, drawing, at, seed, u, lens, fov)
			local x, y = onSheet(find(at), lens, fov)
			drawing(canvas, x, y, Random.new(seed), u)
		end,
		Show = function(self, pictures, index, u, lens, fov)
			local picture = pictures[index]
			if Pictures.isCalm() then
				local dim = picture.Ink:Lerp(EBONY, 0.7)
				canvas:Fill(dim:Lerp(pictures[1].Paper, 0.12), 0.25)
				return
			end
			if allowed[picture] == nil then
				local before = pictures[index - 1]
				local again = before ~= nil and bright(before.Paper)
				allowed[picture] = not bright(picture.Paper) or again or Screen.mayFlash()
			end
			local paper, ink = picture.Paper, picture.Ink
			if not allowed[picture] then
				paper, ink = EBONY, picture.Paper -- too many bright ones in this second: the negative of it
			end
			canvas:Fill(Screen.calm(paper))
			clearTheWay(picture.Close ~= nil)
			drawFigures(picture, lens, ink, picture.Edge, picture.Eyes or paper)
			if picture.Draw then
				self:Draw(picture.Draw, picture.Point, index * 7 + 3, u, lens, fov)
			end
		end,
	}
end

return Pictures
