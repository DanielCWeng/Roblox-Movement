--!strict
--[[
	Trails: what somebody leaves behind on the floor while walking, from the Pawn Shop. Owner: MODES. Flat, small and gone after a
	second: it says where somebody was, never where they are.
]]

local Bodies = require("../../Bodies")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Doubles = require("../../Scenes/Doubles")
local Paper = require("../../Fx/Paper")
local Pool = require("../../Fx/Pool")
local Quality = require("../../Fx/Quality")
local Timeline = require("../../Fx/Timeline")

type Body = ClientTypes.Body

local IVORY, EBONY = Build.rgb(Config.Art.Colors.Ivory), Build.rgb(Config.Art.Colors.Ebony)
local SECONDS = 1.2
local OFF_THE_FLOOR = 4.2 -- studs from the middle of the body to the floor: more is a jump
local LEAST_QUALITY = 0.3
local MOST_SLIPS = 30 -- sheets of paper with writing on them, for everybody together

local Trails = {}

local function fading(part: BasePart, at: CFrame, size: Vector3)
	Timeline.add(SECONDS, function(t)
		local grown = math.min(1, t * 9)
		part.Size = Vector3.new(size.X * grown, size.Y, size.Z * grown)
		part.CFrame = at
		part.Transparency = math.max(0, (t - 0.55) / 0.45)
	end, function()
		Pool.give(part)
	end)
end

local function flat(color: Color3, at: CFrame, size: Vector3)
	fading(Pool.take("Block", size, Pool.Away, { Color = color }), at, size)
end

------------------------------------------------------------------------------------------------
-- A sheet with a move on it
------------------------------------------------------------------------------------------------

type Slip = { Part: BasePart, Text: TextLabel }

local slips: { Slip } = {}
local made = 0
local random = Random.new()

local function notation(): string
	local square = string.char(96 + random:NextInteger(1, 8)) .. random:NextInteger(1, 8)
	local piece = ({ "", "", "N", "B", "R", "Q", "K" })[random:NextInteger(1, 7)]
	return piece .. (if random:NextNumber() < 0.2 then "x" else "") .. square
end

local function slip(): Slip?
	local free = table.remove(slips)
	if free or made >= MOST_SLIPS then
		return free
	end
	made += 1
	local part = Build.part("Block", Vector3.new(1.3, 0.05, 0.9), Pool.Away, IVORY, { Anchored = true, Shadow = false })
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(130, 90)
	gui.Parent = part
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Position, text.Size = UDim2.fromScale(0.05, 0.1), UDim2.fromScale(0.9, 0.8)
	text.TextScaled, text.TextColor3 = true, EBONY
	text.FontFace = Font.new(Config.Art.Fonts.Display.Family)
	text.Parent = gui
	part.Parent = workspace:FindFirstChild("Effects")
	return { Part = part, Text = text }
end

local function note(at: CFrame)
	local one = slip()
	if not one then
		return
	end
	one.Text.Text = notation()
	Timeline.add(SECONDS, function(t)
		one.Part.CFrame = at * CFrame.new(0, 0.5 * (1 - math.min(1, t * 6)), 0)
		one.Part.Transparency = math.max(0, (t - 0.55) / 0.45)
		one.Text.TextTransparency = one.Part.Transparency
	end, function()
		one.Part.CFrame = Pool.Away
		table.insert(slips, one)
	end)
end

------------------------------------------------------------------------------------------------
-- The three of them
------------------------------------------------------------------------------------------------

-- One horseshoe: a bar and two sides, open at the back.
local function hoof(at: CFrame, color: Color3)
	flat(color, at * CFrame.new(0, 0, -0.26), Vector3.new(0.62, 0.05, 0.2))
	for side = -1, 1, 2 do
		flat(
			color,
			at * CFrame.new(side * 0.24, 0, 0.06) * CFrame.Angles(0, side * 0.12, 0),
			Vector3.new(0.18, 0.05, 0.56)
		)
	end
end

type Mark = { Apart: number, Draw: (at: CFrame, count: number, body: Body) -> () }

local MARKS: { [string]: Mark } = {
	TrailSquares = {
		Apart = 1.7,
		Draw = function(at, count, body)
			local side = if count % 2 == 0 then 0.5 else -0.5
			local color = if count % 2 == 0 then IVORY else Build.rgb(body.Character.Colors.Main)
			flat(color, at * CFrame.new(side, 0, 0), Vector3.new(0.95, 0.05, 0.95))
		end,
	},
	TrailNotes = {
		Apart = 3.4,
		Draw = function(at, count)
			note(
				at
					* CFrame.new(if count % 2 == 0 then 0.5 else -0.5, 0, 0)
					* CFrame.Angles(0, random:NextNumber(-0.5, 0.5), 0)
			)
		end,
	},
	-- Two on one side, one on the other, like the move.
	TrailHoofs = {
		Apart = 2.1,
		Draw = function(at, count)
			hoof(at * CFrame.new(if count % 3 == 2 then 0.75 else -0.35, 0, 0), EBONY)
		end,
	},
}

local walked: { [Body]: { At: Vector3, Count: number } } = setmetatable({}, { __mode = "k" }) :: any

-- One mark on the floor at this place, looking the way somebody walks.
function Trails.mark(id: string, at: CFrame, count: number, body: Body)
	local mark = MARKS[id]
	if mark then
		mark.Draw(at * CFrame.new(0, 0.04 + count % 5 * 0.004, 0), count, body)
	end
end

function Trails.has(id: string): boolean
	return MARKS[id] ~= nil
end

-- Studs from one mark to the next.
function Trails.apart(id: string): number
	return MARKS[id].Apart
end

-- A few times a second, for everybody who has one.
function Trails.look()
	for _, body in Bodies.all() do
		local id = body.Model:GetAttribute("WalkTrail")
		local mark = if type(id) == "string" then MARKS[id] else nil
		if not mark or not body.Player then
			continue
		end
		local at = body.Root.Position
		local own = walked[body]
		if not own then
			own = { At = at, Count = 0 }
			walked[body] = own
		end
		local way = Vector3.new(at.X - own.At.X, 0, at.Z - own.At.Z)
		if way.Magnitude < mark.Apart then
			continue
		end
		own.At = at
		local height = Paper.floor(at, 8)
		if
			way.Magnitude < mark.Apart * 6 -- further than that somebody has put them there
			and height
			and at.Y - height < OFF_THE_FLOOR
			and Quality.at(at, true) >= LEAST_QUALITY
			and not Doubles.isCovered(body)
		then
			own.Count += 1
			Trails.mark(id :: string, CFrame.lookAlong(Vector3.new(at.X, height, at.Z), way.Unit), own.Count, body)
		end
	end
end

return Trails
