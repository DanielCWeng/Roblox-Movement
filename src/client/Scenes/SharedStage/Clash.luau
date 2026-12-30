--!strict
-- Two Boards and One Board: two domains at once, and how it ends. Everything is in the colours of whoever they are.

local Air = require("../Air")
local Blows = require("../Blows")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Dome = require("../../Model/Dome")
local Events = require("../../Events")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local TwoShells = require("../TwoShells")

type Stage = ClientTypes.Stage

local WARM = Color3.fromRGB(255, 246, 226)
local MIDDLE = -8 -- the line between the two, seen from the first
local LID = 31

local function colorsOf(stage: Stage, index: number): (Color3, Color3)
	local body = stage.Cast[index]
	if body then
		local main, ink = Build.rgb(body.Character.Colors.Main), Build.rgb(body.Character.Colors.Ink)
		local other = stage.Cast[1]
		if index == 2 and other and other.Character == body.Character then
			return main:Lerp(Color3.new(1, 1, 1), 0.55), ink:Lerp(main, 0.3) -- against yourself: the paler one is the other
		end
		return main, ink
	end
	return Color3.fromRGB(232, 226, 214), Color3.fromRGB(40, 38, 46)
end

local function put(stage: Stage, size: Vector3, at: CFrame, color: Color3, neon: boolean?): BasePart
	local part = Build.part("Block", size, at, color, {
		Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
		Anchored = true,
		Shadow = false,
	})
	part.Parent = stage.Folder
	stage.Maid:Add(part)
	return part
end

-- One picture, cut on a slant; both of them in the same second.
local SLANT = math.rad(14)
local function sameTime(stage: Stage)
	stage:World("Spotlight")
	stage:Swell(0.1, stage.Seconds - 0.08)
	for index = 1, 2 do
		stage:Pose(index, "Domain", { Speed = 0.8 })
		-- Each in the light of the other one's world.
		stage:Rim(index, (Blows.colors(stage.Cast[3 - index])), { Side = if index == 1 then -1 else 1 })
	end
	if not stage.Close then
		return
	end
	local halves: { { Part: BasePart, Side: number } } = {}
	for index = 1, 2 do
		-- The first one stands at -x, which is on the right of the picture.
		local side = if index == 1 then -1 else 1
		local main, ink = colorsOf(stage, index)
		table.insert(
			halves,
			{ Part = put(stage, Vector3.new(30, 50, 0.4), CFrame.identity, main:Lerp(ink, 0.18)), Side = side }
		)
		for stripe = 1, 4 do
			local part = put(stage, Vector3.new(1.1, 50, 0.4), CFrame.identity, main:Lerp(ink, 0.45))
			table.insert(halves, { Part = part, Side = side * (0.2 + stripe * 0.17) })
		end
	end
	local line = put(stage, Vector3.new(0.22, 50, 0.4), CFrame.identity, WARM, true)
	stage:Each(function(t)
		local shut = 1 - (1 - math.clamp(t / 0.3, 0, 1)) ^ 3
		local slant = stage.Origin * CFrame.new(0, 4, 5) * CFrame.Angles(0, 0, SLANT)
		for i, half in halves do
			local isPanel = math.abs(half.Side) == 1
			local x = if isPanel
				then half.Side * (15 + 20 * (1 - shut))
				else half.Side * 14 + half.Side * 26 * (1 - shut)
			half.Part.CFrame = slant * CFrame.new(x, 0, if isPanel then 0.6 else 0.3 - i * 0.004)
		end
		line.CFrame = slant * CFrame.new(0, 0, -0.1)
		line.Transparency = 1 - shut
	end)
end

local ROWS, SHUT = 6, 1.15 -- seconds until the two lids meet
-- Two small people, and a world closes over each of them. Where the two meet it grinds, and holds.
local function twoLids(stage: Stage)
	stage:World("Open")
	stage:Impact(SHUT, Blows.seam(stage.Cast[1], stage.Cast[2]))
	stage:Shake(SHUT, Vector3.new(0.2, 1.4, 0), 0.4, 3)
	Air.dust(stage, SHUT, Vector3.new(0, 0, MIDDLE), 20, { Count = 22, Size = 1.8, Up = 0.3 })
	stage:Pose(1, "Domain", { From = 1 })
	stage:Pose(2, "Domain", { From = 1 })
	if not stage.Close then
		return
	end
	local folder = Instance.new("Folder")
	folder.Parent = stage.Folder
	stage.Maid:Add(folder)
	local lids = {}
	for index = 1, 2 do
		local main, ink = colorsOf(stage, index)
		lids[index] = Dome.new({
			Radius = LID,
			Rows = ROWS,
			Around = 26,
			Colors = { main:Lerp(ink, 0.3), ink },
			Gap = 0.012,
			Thick = 1.4,
			Half = if index == 1 then 1 else -1,
		}, folder)
		for x = -4, 4 do
			for z = 0, 4 do
				put(
					stage,
					Vector3.new(7.9, 0.4, 7.9),
					stage.Origin * CFrame.new(x * 8, -0.2, MIDDLE + (z + 0.5) * 8 * (if index == 1 then 1 else -1)),
					if (x + z) % 2 == 0 then main:Lerp(ink, 0.25) else ink
				)
			end
		end
	end
	local arch = TwoShells.arch(folder, LID - 0.8, 1)
	local floorSeam = put(stage, Vector3.new(LID * 2, 0.1, 0.3), stage.Origin * CFrame.new(0, 0.06, MIDDLE), WARM, true)
	for row = 1, ROWS do
		stage:Sound("BoardClack", SHUT * (row / ROWS) ^ 0.75)
	end
	stage:Hold(SHUT - 0.03, 0.12)
	stage:Blow("BoardGroan", SHUT)
	stage:Each(function(t)
		local share = math.clamp(t / SHUT, 0, 1) ^ 1.33 * ROWS / (ROWS + 1)
		-- They meet, grind for a moment, and stand still.
		local grind = if t > SHUT then math.sin(t * 95) * 0.22 * math.max(0, 1 - (t - SHUT) * 5) else 0
		for index, lid in lids do
			local way = if index == 1 then 1 else -1
			lid.Draw(stage.Origin * CFrame.new(grind * way, -0.2, MIDDLE + 0.12 * way), share)
		end
		local glow = math.clamp((t - SHUT) * 9, 0, 1)
		arch(stage.Origin * CFrame.new(0, -0.2, 0), MIDDLE, 0.55 * glow)
		floorSeam.Size = Vector3.new(LID * 2, 0.1, 0.1 + 0.4 * glow)
	end)
end

local FISTS_AT = 0.66 -- share of the shot

-- Both worlds, side by side; then down to the two who stand in them, and up with the fists.
local function theSeam(stage: Stage)
	local fists = stage.Seconds * FISTS_AT
	stage:Sound("SceneImpact")
	stage:Sound("ClockSlap", fists)
	for index = 1, 2 do
		stage:Pose(index, "Stare")
		stage:Pose(index, "Fists", { At = fists - 0.12 })
		stage:Rim(index, WARM, { Side = if index == 1 then 1 else -1 })
	end
	if not stage.Close then
		return
	end
	local light = put(stage, Vector3.one, CFrame.identity, WARM, true)
	stage:Each(function(t)
		local pulse = if t < fists then 0 else math.exp(-(t - fists) * 7)
		light.Size = Vector3.new(120, 0.12, 0.35 + 2.4 * pulse)
		light.CFrame = stage.Origin * CFrame.new(0, 0.06, MIDDLE)
		light.Transparency = 0.1 + 0.5 * pulse
	end)
end

local CELL, DEEP = 8, 6 -- a square of the loser's floor; how many rows of it there are
-- The loser's half as it was: the server has already given the room to the winner.
local function loserFloor(stage: Stage, add: (x: number, row: number, isLight: boolean) -> ())
	for row = 0, DEEP - 1 do
		for x = -4, 4 do
			add(x, row, (x + row) % 2 == 0)
		end
	end
end

local GIVES_AT = 0.42 -- seconds

-- The winner is the first of the cast. One blow, and the floor under the other one breaks.
local function itGives(stage: Stage)
	stage:Swell(0, GIVES_AT - 0.06)
	stage:Hold(GIVES_AT - 0.03, 0.1)
	stage:Impact(GIVES_AT, Blows.hit(stage.Cast[1], { Of = 2, Part = "UpperTorso" }))
	stage:Shake(GIVES_AT, Vector3.new(-0.5, 0.1, 0), 0.3, 4)
	stage:Rim(1, WARM, { Side = -1 })
	stage:Rim(2, WARM, { Side = 1 })
	stage:Strike(1, "M1_4", GIVES_AT, { Speed = 0.8 })
	stage:Twos(0, GIVES_AT - 0.08)
	stage:Pose(2, "GuardBreak", { Speed = 0.3 })
	stage:Pose(2, "Struck", { At = GIVES_AT, Fade = 0, Speed = 0.4 })
	stage:Blow("BoardGroan", GIVES_AT)
	stage:Each(function(t)
		local u = 1 - math.exp(-5 * math.max(0, t - GIVES_AT))
		stage:Place(2, CFrame.new(0, 0, -13.6 - 5 * u) * CFrame.Angles(0, math.pi, 0))
	end)
	if not stage.Close then
		return
	end
	local lostMain, lostInk = colorsOf(stage, 2)
	loserFloor(stage, function(x, row, isLight)
		put(
			stage,
			Vector3.new(CELL - 0.1, 0.35, CELL - 0.1),
			stage.Origin * CFrame.new(x * CELL, -0.14, MIDDLE - (row + 0.5) * CELL),
			if isLight then lostMain:Lerp(lostInk, 0.3) else lostInk
		)
	end)
	local random = Random.new(11)
	local cracks: { { Part: BasePart, From: Vector3, To: Vector3, At: number, Width: number } } = {}
	for branch = 1, 7 do
		local from = Vector3.new((branch - 4) * 3.2, 0.07, MIDDLE - 4)
		for step = 1, 5 do
			local to = from + Vector3.new(random:NextNumber(-2.4, 2.4), 0, -random:NextNumber(0.9, 3))
			local part = put(stage, Vector3.one * 0.1, CFrame.identity, WARM, true)
			table.insert(cracks, {
				Part = part,
				From = from,
				To = to,
				At = GIVES_AT + step * 0.05 + math.abs(branch - 4) * 0.02,
				Width = 0.26 - step * 0.042,
			})
			from = to
		end
	end
	stage:Each(function(t)
		for _, crack in cracks do
			local u = math.clamp((t - crack.At) / 0.06, 0, 1)
			local tip = crack.From:Lerp(crack.To, u)
			crack.Part.Size = Vector3.new(crack.Width, 0.1, (tip - crack.From).Magnitude + 0.1)
			crack.Part.CFrame = stage.Origin * CFrame.lookAt((tip + crack.From) / 2, crack.To)
			crack.Part.Transparency = if u <= 0 then 1 else 0
		end
	end)
end

local function thePageTurns(stage: Stage)
	stage:Pose(1, "Domain", { From = 0.15 })
	stage:Pose(2, "ThrowsArms")
	local winner = stage.Cast[1]
	local domain = winner and winner.Character.Moves.Domain
	if domain and stage.Viewer ~= "Watcher" then
		Events.Titled:Fire(string.upper(Names.text(domain.Name)), nil)
	end
	local main, ink = colorsOf(stage, 1)
	local lostMain, lostInk = colorsOf(stage, 2)
	for row = 0, DEEP - 1 do
		stage:Sound("BoardClack", 0.2 + row * 0.13)
	end
	if not stage.Close then
		return
	end
	type Tile = { Front: BasePart, Back: BasePart, At: CFrame, Delay: number }
	local tiles: { Tile } = {}
	loserFloor(stage, function(x, row, isLight)
		local size = Vector3.new(CELL - 0.1, 0.35, CELL - 0.1)
		table.insert(tiles, {
			Front = put(stage, size, CFrame.identity, if isLight then lostMain:Lerp(lostInk, 0.3) else lostInk),
			Back = put(stage, size, CFrame.identity, if isLight then main:Lerp(ink, 0.3) else ink),
			At = CFrame.new(x * CELL, 0, MIDDLE - (row + 0.5) * CELL),
			Delay = 0.16 + row * 0.12 + math.abs(x) * 0.012,
		})
	end)
	local edge = put(stage, Vector3.one, CFrame.identity, WARM, true)
	stage:Each(function(t)
		for _, tile in tiles do
			local u = math.clamp((t - tile.Delay) / 0.32, 0, 1)
			u = u * u * (3 - 2 * u)
			-- Over its far edge, like a page, and down again in the same place.
			local at = stage.Origin
				* tile.At
				* CFrame.new(0, 0.06 + 5.5 * math.sin(u * math.pi), 0)
				* CFrame.Angles(-u * math.pi, 0, 0)
			tile.Front.CFrame = at * CFrame.new(0, 0.18, 0)
			tile.Back.CFrame = at * CFrame.new(0, -0.18, 0)
		end
		local front = MIDDLE - DEEP * CELL * math.clamp((t - 0.16) / 0.74, 0, 1)
		edge.Size = Vector3.new(CELL * 9, 0.14, 0.7)
		edge.CFrame = stage.Origin * CFrame.new(0, 0.5, front)
		edge.Transparency = if t > 0.9 then 1 else 0
	end)
end

return {
	Open = {
		["Same time"] = sameTime,
		["Two lids"] = twoLids,
		["The seam"] = theSeam,
	},
	End = {
		["It gives"] = itGives,
		["The page turns"] = thePageTurns,
	},
}
