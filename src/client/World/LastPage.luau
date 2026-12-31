--!strict
--[[
	LastPage: the last page of the highest book turns, and somebody draws seven pieces holding hands on it.
	For everyone who can see it; after a while it is closed again. docs/v3/MAP.md, section 6.
]]

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local MapVoice = require("./MapVoice")
local RunService = game:GetService("RunService")

local OPEN_SECONDS = 14
local TURN = 0.7
local SIZE, BASELINE = 1.12, 0.6
local DRAWING = 0.5 -- seconds a figure takes
local APART = 1.34
local DRAWN: Bench.Options = { Drawn = true, Shadow = false, Material = Enum.Material.SmoothPlastic }

-- Each a few strokes, seen from above: { across, along, x, up from the line they stand on }.
local HEADS: { [string]: { { number } } } = {
	Pawn = { { 0.42, 0.42, 0, 1.05 } },
	Rook = { { 0.7, 0.3, 0, 1.3 }, { 0.14, 0.2, -0.26, 1.52 }, { 0.14, 0.2, 0, 1.52 }, { 0.14, 0.2, 0.26, 1.52 } },
	Knight = { { 0.36, 0.7, 0.08, 1.35 }, { 0.4, 0.26, -0.24, 1.4 } },
	Bishop = { { 0.4, 0.6, 0, 1.45 }, { 0.14, 0.16, 0, 1.84 } },
	Queen = { { 0.6, 0.24, 0, 1.6 }, { 0.12, 0.26, -0.24, 1.84 }, { 0.12, 0.32, 0, 1.86 }, { 0.12, 0.26, 0.24, 1.84 } },
	King = { { 0.52, 0.3, 0, 1.7 }, { 0.12, 0.46, 0, 2.06 }, { 0.34, 0.12, 0, 2.1 } },
}
local LINE = { "Pawn", "Rook", "Knight", "Bishop", "Queen", "King", "Pawn" }
local BODY: { [string]: number } = { Pawn = 0.85, Rook = 1.15, Knight = 1.05, Bishop = 1.2, Queen = 1.5, King = 1.6 }

local LastPage = {}

local busy = false

local function figure(bench: Bench.Bench, kind: string, x: number, first: boolean)
	local height = BODY[kind]
	local function stroke(wide: number, long: number, across: number, up: number)
		bench:block(
			Vector3.new(wide, 0.05, long) * SIZE,
			CFrame.new((x + across) * SIZE, 0.05, BASELINE - up * SIZE),
			"Ink",
			DRAWN
		)
	end
	stroke(0.8, 0.18, 0, 0.09)
	stroke(0.34, height, 0, height / 2)
	for _, part in HEADS[kind] do
		stroke(part[1], part[2], part[3], part[4])
	end
	if not first then
		stroke(0.9, 0.09, -0.66, 0.62) -- the hand of the one before
	end
end

function LastPage.open(at: CFrame)
	local page: BasePart?
	for _, item in game:GetService("CollectionService"):GetTagged("Interest") do
		if item:GetAttribute("Kind") == "LastPage" then
			page = item :: BasePart
		end
	end
	if busy or not page then
		return
	end
	busy = true
	local cover: BasePart = page
	local folder = Instance.new("Folder")
	folder.Name = "Drawing"
	folder.Parent = workspace
	local bench = Bench.new(folder, at, 1)
	bench:block(cover.Size - Vector3.new(0.3, 0.06, 0.3), CFrame.new(0, -0.04, 0), "Ivory++", DRAWN)
	MapVoice.once("Page", at.Position)
	local hinge = CFrame.new(-cover.Size.X / 2, 0, 0)
	local began, drawn = os.clock(), 0
	local connection: RBXScriptConnection
	connection = RunService.PreSimulation:Connect(function()
		local since = os.clock() - began
		local opened = math.min(since / TURN, (OPEN_SECONDS - since) / TURN, 1)
		local angle = math.max(0, opened * opened * (3 - 2 * opened)) * math.rad(172)
		cover.CFrame = at * hinge * CFrame.Angles(0, 0, angle) * hinge:Inverse()
		if drawn < #LINE and since > TURN + drawn * DRAWING then
			drawn += 1
			if drawn % 2 == 1 then
				MapVoice.once("Scribble", at.Position, 0.9)
			end
			figure(bench, LINE[drawn], (drawn - (#LINE + 1) / 2) * APART, drawn == 1)
		end
		if since >= OPEN_SECONDS then
			connection:Disconnect()
			cover.CFrame = at
			folder:Destroy()
			busy = false
		end
	end)
end

return LastPage
