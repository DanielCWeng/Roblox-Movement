--!strict
--[[
	Studio: the room of Guess the Rating. A violet checkered floor, and all the way round and up the windows of the people who
	watch. They can go dark, lean in, put their hands to their faces, and fall over. The same builder makes the half of a clash.
]]

local Build = require("../../../Model/Build")
local Chat = require("../Chat")
local ClientTypes = require("../../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Quality = require("../../../Fx/Quality")

type Window = {
	Parts: { BasePart },
	Offsets: { CFrame },
	Screen: BasePart,
	Color: Color3,
	Base: CFrame, -- from the middle of the room
	Out: Vector3, -- away from the middle
	Order: number, -- 0..1: when it lights up
	Lit: boolean,
}
type Square = { Part: BasePart, At: CFrame }
export type Studio = {
	Center: CFrame,
	Windows: { Window },
	Squares: { Square },
	Board: Board?,
	Lean: number,
	Calm: boolean,
	Gone: boolean, -- it falls apart: nobody else may move the windows
}
type Board = { Lines: { TextLabel }, Rule: TextLabel, Until: number, Parts: { Square } }

local INK, PURPLE = Color3.fromRGB(24, 16, 42), Color3.fromRGB(96, 68, 160)
local FRAME = Color3.fromRGB(44, 32, 74)
local DARK = Color3.fromRGB(30, 22, 50)
local SHADE = Color3.fromRGB(26, 16, 40)
local CREAM = Color3.fromRGB(255, 236, 210)
local RED = Color3.fromRGB(215, 40, 45)
local SCREENS = {
	Color3.fromRGB(150, 112, 232),
	Color3.fromRGB(196, 170, 255),
	Color3.fromRGB(255, 226, 186),
	Color3.fromRGB(116, 92, 206),
	Color3.fromRGB(232, 206, 255),
}
local FIRST, BEHIND = 80, 7 -- radius of the lowest ring of windows; how much farther each next one is
local AROUND, WIDE, TALL, STEP = 28, 16.4, 9.6, 11
local WALL_GAP = math.rad(25) -- room for the wall of messages behind the owner
local CELL = 10 -- side of a floor square
local LEANS_FROM = 24 -- studs of the floor lost in a clash before his wall begins to tip
local MANY = 26 -- parts per frame while building
local DARK_SQUARE = Color3.fromRGB(40, 28, 70)

local Studio = {}

local all: { [Instance]: Studio } = {}

-- Head, shoulders, and the hands that lie behind the shoulders until there is a reason.
local HANDS_DOWN, HANDS_UP = CFrame.new(0, -3.2, 0.1), CFrame.new(0, 0.4, 0.62)

local function window(studio: Studio, folder: Instance, ring: number, turn: number, random: Random)
	local radius, height = FIRST + ring * BEHIND, 6.2 + ring * STEP
	local base = CFrame.Angles(0, turn, 0) * CFrame.new(0, height, radius) * CFrame.Angles(math.rad(-5 * ring), 0, 0)
	local color = SCREENS[random:NextInteger(1, #SCREENS)]:Lerp(PURPLE, random:NextNumber(0, 0.35))
	local lean, big = random:NextNumber(-0.8, 0.8), random:NextNumber(0.85, 1.15)
	local parts, offsets = {}, {}
	local function add(size: Vector3, at: CFrame, tint: Color3, neon: boolean?): BasePart
		local part = Build.part("Block", size, studio.Center * base * at, tint, {
			Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = folder
		table.insert(parts, part)
		table.insert(offsets, at)
		return part
	end
	-- The front of a window is its -z.
	add(Vector3.new(WIDE, TALL, 0.6), CFrame.identity, FRAME)
	local screen = add(Vector3.new(WIDE - 1, TALL - 1.7, 0.4), CFrame.new(0, -0.35, -0.2), color, true)
	add(
		Vector3.new(1.4, 0.36, 0.3),
		CFrame.new(-WIDE / 2 + 1.5, TALL / 2 - 0.5, -0.4),
		if ring % 2 == 0 then RED else CREAM,
		true
	)
	add(Vector3.new(2.7, 3, 0.5) * big, CFrame.new(lean, 0.5, -0.55) * CFrame.Angles(0, 0, lean * 0.12), SHADE)
	add(Vector3.new(6.6 * big, 2.7, 0.5), CFrame.new(lean * 0.6, -2.7, -0.5), SHADE)
	add(Vector3.new(4.2 * big, 1.7, 0.7), CFrame.new(lean, 0, -0.7) * HANDS_DOWN, SHADE)
	table.insert(studio.Windows, {
		Parts = parts,
		Offsets = offsets,
		Screen = screen,
		Color = color,
		Base = base,
		Out = base.Position * Vector3.new(1, 0, 1) / radius,
		Order = math.clamp(ring / 5 + random:NextNumber(0, 0.2), 0, 1),
		Lit = true,
	})
end

-- The wall of messages, with the lamp over it.
local function board(studio: Studio, folder: Instance, side: number)
	local own = Instance.new("Folder")
	own.Name = "Wall"
	own.Parent = folder
	local at = studio.Center * CFrame.Angles(0, if side < 0 then math.pi else 0, 0) * CFrame.new(0, 19, FIRST - 2)
	local function add(size: Vector3, offset: CFrame, color: Color3, neon: boolean?): BasePart
		local part = Build.part("Block", size, at * offset, color, {
			Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			Anchored = true,
			Shadow = false,
		})
		part.Parent = own
		return part
	end
	add(Vector3.new(54, 34, 1), CFrame.new(0, 0, 0.8), FRAME)
	local face = add(Vector3.new(52, 32, 1), CFrame.identity, INK)
	for side = -1, 1, 2 do
		add(Vector3.new(0.8, 34, 1.4), CFrame.new(27.2 * side, 0, 0.2), Chat.Lilac, true)
	end
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(1040, 640)
	gui.LightInfluence = 0
	gui.Brightness = 1.5
	gui.Parent = face
	local lines: { TextLabel } = {}
	local function label(position: UDim2, size: UDim2, color: Color3): TextLabel
		local text = Instance.new("TextLabel")
		text.BackgroundTransparency = 1
		text.Position, text.Size = position, size
		text.TextScaled = true
		text.TextColor3 = color
		text.FontFace = Font.new(Config.Art.Fonts.Display.Family)
		text.Parent = gui
		return text
	end
	for i = 0, 15 do
		local column, row = i % 2, math.floor(i / 2)
		local line = label(
			UDim2.fromScale(0.04 + column * 0.48, 0.03 + row * 0.12),
			UDim2.fromScale(0.44, 0.1),
			({ CREAM, Chat.Lilac, Color3.new(1, 1, 1) })[i % 3 + 1]
		)
		line.TextXAlignment = Enum.TextXAlignment.Left
		line.Text = Chat.guess()
		table.insert(lines, line)
	end
	local rule = label(UDim2.fromScale(0.05, 0.1), UDim2.fromScale(0.9, 0.8), CREAM)
	rule.TextWrapped = true
	rule.Visible = false
	Studio.lamp(own, at * CFrame.new(0, 21.5, -0.5), 1.6)
	local parts: { Square } = {}
	for _, part in own:GetChildren() :: { any } do
		table.insert(parts, { Part = part, At = studio.Center:ToObjectSpace(part.CFrame) })
	end
	studio.Board = { Lines = lines, Rule = rule, Until = 0, Parts = parts }
end

-- The red ON AIR lamp. Returns a function that switches it.
function Studio.lamp(folder: Instance, at: CFrame, scale: number): (on: boolean) -> ()
	local case = Build.part("Block", Vector3.new(9.4, 3.8, 0.8) * scale, at, INK, { Anchored = true, Shadow = false })
	local face = Build.part("Block", Vector3.new(8.6, 3, 0.5) * scale, at * CFrame.new(0, 0, -0.3 * scale), RED, {
		Anchored = true,
		Shadow = false,
	})
	case.Parent, face.Parent = folder, folder
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(344, 120)
	gui.LightInfluence = 0
	gui.Parent = face
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Position, text.Size = UDim2.fromScale(0.06, 0.12), UDim2.fromScale(0.88, 0.76)
	text.Text, text.TextScaled = "ON AIR", true
	text.FontFace = Font.new(Config.Art.Fonts.Display.Family)
	text.Parent = gui
	local function switch(on: boolean)
		face.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
		face.Color = if on then RED else Color3.fromRGB(58, 14, 20)
		text.TextColor3 = if on then CREAM else Color3.fromRGB(96, 40, 44)
	end
	switch(true)
	return switch
end

-- side: nil for the whole room, 1 or -1 for the half behind +z or -z.
function Studio.build(folder: Folder, center: CFrame, maid: ClientTypes.Maid, side: number?): Studio
	local studio: Studio = {
		Center = center,
		Windows = {},
		Squares = {},
		Board = nil,
		Lean = 0,
		Calm = true,
		Gone = false,
	}
	all[folder] = studio
	maid:Add(function()
		if all[folder] == studio then
			all[folder] = nil
		end
	end)
	local random = Random.new(2000)
	local made = 0
	local function rest(parts: number)
		made += parts
		if made >= MANY then
			made = 0
			task.wait()
		end
	end
	local function plain(size: Vector3, at: CFrame, color: Color3)
		local part = Build.part("Block", size, center * at, color, { Anchored = true, Shadow = false })
		part.Parent = folder
	end

	if not side then
		plain(Vector3.new(330, 2, 330), CFrame.new(0, -1.2, 0), INK)
		plain(Vector3.new(330, 2, 330), CFrame.new(0, 92, 0), INK)
		for i = 0, 11 do
			plain(
				Vector3.new(84, 96, 2),
				CFrame.Angles(0, i / 12 * math.pi * 2, 0) * CFrame.new(0, 45, 142),
				Color3.fromRGB(17, 11, 30)
			)
		end
	end
	-- On small devices only the light squares are pieces of their own; the dark ones are one slab under them.
	local simple = Quality.limits().Detail < 0.6
	if simple then
		local wide = CELL * 15
		local deep = if side then wide / 2 else wide
		plain(Vector3.new(wide, 0.4, deep), CFrame.new(0, -0.3, (side or 0) * wide / 4), DARK_SQUARE)
	end
	local reach = Config.Fight.Domain.FloorRadius + 4
	for x = -7, 7 do
		for z = -7, 7 do
			local at = Vector3.new(x * CELL, 0, z * CELL)
			if at.Magnitude > reach + 4 or (side and z * side < 0) then
				continue
			end
			local light = (x + z) % 2 == 0
			if simple and not light then
				continue
			end
			local here = CFrame.new(at.X, -0.22, at.Z)
			local part = Build.part(
				"Block",
				Vector3.new(CELL - 0.14, 0.4, CELL - 0.14),
				center * here,
				if light then PURPLE else DARK_SQUARE,
				{ Anchored = true, Shadow = false, Reflectance = 0.04 }
			)
			part.Parent = folder
			table.insert(studio.Squares, { Part = part, At = here })
			rest(1)
		end
	end
	local rings = if simple then 2 elseif side then 3 else 5
	board(studio, folder, side or 1)
	local wallAt = if side == -1 then math.pi else 0
	for ring = 0, rings - 1 do
		for i = 0, AROUND - 1 do
			local turn = (i + (ring % 2) * 0.5) / AROUND * math.pi * 2
			local offset = (turn - wallAt + math.pi) % (math.pi * 2) - math.pi -- 0 is behind the owner
			local isBehind = ring < 4 and math.abs(offset) < WALL_GAP
			local isMine = not side or math.cos(turn) * side > 0.05
			if isMine and not isBehind then
				window(studio, folder, ring, turn, random)
				rest(6)
			end
		end
	end
	-- The ring light, hung over everything.
	if not side then
		for i = 0, 31 do
			local part = Build.part(
				"Block",
				Vector3.new(4.9, 1.1, 1.8),
				center * CFrame.Angles(0, i / 32 * math.pi * 2, 0) * CFrame.new(0, 52, 24),
				CREAM,
				{ Material = Enum.Material.Neon, Anchored = true, Shadow = false }
			)
			part.Parent = folder
			rest(1)
		end
	end
	return studio
end

function Studio.of(folder: Instance): Studio?
	return all[folder]
end

-- The one this place in the world is part of.
function Studio.at(place: Vector3): Studio?
	for _, studio in all do
		if (studio.Center.Position - place).Magnitude < 90 then
			return studio
		end
	end
	return nil
end

-- share: 0 all dark, 1 all lit, ring after ring.
function Studio.light(studio: Studio, share: number)
	for _, one in studio.Windows do
		local lit = one.Order <= share * 1.001 and share > 0
		if lit ~= one.Lit then
			one.Lit = lit
			one.Screen.Color = if lit then one.Color else DARK
			one.Screen.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
end

local function move(studio: Studio, where: (Window) -> CFrame)
	local parts, frames = {}, {}
	for _, one in studio.Windows do
		local at = studio.Center * where(one)
		for i, part in one.Parts do
			table.insert(parts, part)
			table.insert(frames, at * one.Offsets[i])
		end
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Everybody comes closer, by so many studs.
function Studio.lean(studio: Studio, studs: number)
	if studio.Gone or math.abs(studs - studio.Lean) < 0.02 then
		return
	end
	studio.Lean = studs
	move(studio, function(one)
		return one.Base - one.Out * studs
	end)
end

-- calm false: all of them put their hands to their faces.
function Studio.mood(studio: Studio, calm: boolean)
	if studio.Calm == calm or studio.Gone then
		return
	end
	studio.Calm = calm
	for _, one in studio.Windows do
		local hands = #one.Parts
		one.Offsets[hands] = one.Offsets[hands]
			* (if calm then HANDS_UP:Inverse() * HANDS_DOWN else HANDS_DOWN:Inverse() * HANDS_UP)
		one.Parts[hands].CFrame = studio.Center * (one.Base - one.Out * studio.Lean) * one.Offsets[hands]
	end
end

-- One word on the whole wall for a while; without words the messages go on. Several lines
-- stand at the left edge, so that the numbers over somebody's head never cover their ends.
function Studio.say(studio: Studio, words: string?, seconds: number?)
	local wall = studio.Board
	if wall then
		wall.Until = if words then os.clock() + (seconds or 2) else 0
		local lines = words ~= nil and words:find("\n") ~= nil
		wall.Rule.Text = words or ""
		wall.Rule.TextXAlignment = if lines then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
		wall.Rule.Visible = words ~= nil
		for _, line in wall.Lines do
			line.Visible = words == nil
		end
	end
end

-- New messages come in from below, a few times a second.
function Studio.talk(studio: Studio)
	local wall = studio.Board
	if not wall then
		return
	elseif wall.Rule.Visible then
		if os.clock() > wall.Until then
			Studio.say(studio, nil)
		end
		return
	end
	local lines = wall.Lines
	for i = 1, #lines - 1 do
		lines[i].Text = lines[i + 1].Text
	end
	lines[#lines].Text = Chat.guess()
end

-- seconds: how long ago it began to fall.
function Studio.fall(studio: Studio, seconds: number)
	studio.Gone = true
	Studio.light(studio, math.max(0, 1 - seconds * 5))
	move(studio, function(one)
		local own = math.max(0, seconds - one.Order * 0.12)
		return CFrame.new(one.Out * own * 26 - Vector3.new(0, 130 * own * own, 0))
			* one.Base
			* CFrame.Angles(-own * 2.4, own * (one.Order - 0.5) * 3, 0)
	end)
	for i, square in studio.Squares do
		local far = square.At.Position.Magnitude / 64
		local own = math.max(0, seconds - 0.15 - (1 - far) * 0.2)
		square.Part.CFrame = studio.Center
			* CFrame.new(0, -90 * own * own, 0)
			* square.At
			* CFrame.Angles(own * (i % 3 - 1) * 2, 0, own * (i % 2) * 2)
	end
end

-- Some of them jump up: their windows turn white for a blink.
function Studio.flash(studio: Studio, count: number)
	if studio.Gone or #studio.Windows == 0 then
		return
	end
	local random = Random.new()
	for _ = 1, count do
		local one = studio.Windows[random:NextInteger(1, #studio.Windows)]
		if one.Lit then
			one.Screen.Color = Color3.new(1, 1, 1)
			task.delay(random:NextNumber(0.08, 0.2), function()
				one.Screen.Color = if one.Lit then one.Color else DARK
			end)
		end
	end
end

-- Half of a clash: only what lies on its own side of the seam. Whoever has lost half of the way sees his wall lean over.
function Studio.cut(studio: Studio, side: number, seam: number)
	for _, square in studio.Squares do
		square.Part.Transparency = if (square.At.Position.Z - seam) * side > -CELL / 2 then 0 else 1
	end
	for _, one in studio.Windows do
		local shown = if (one.Base.Position.Z - seam) * side > 0 then 0 else 1
		for _, part in one.Parts do
			part.Transparency = shown
		end
	end
	local wall = studio.Board
	if wall then
		local lost = math.max(0, seam * side)
		local tip = math.clamp((lost - LEANS_FROM) / 30, 0, 1)
		local foot = CFrame.new(0, 0, side * (FIRST - 2))
		for _, one in wall.Parts do
			one.Part.CFrame = studio.Center
				* foot
				* CFrame.Angles(-side * tip * 0.5, 0, tip * 0.12)
				* foot:Inverse()
				* one.At
		end
	end
end

return Studio
