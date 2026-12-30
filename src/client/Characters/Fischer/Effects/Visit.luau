--!strict
--[[
	Visit: Fischer in somebody else's domain. Round his feet is always a circle of plain floor. The boards belong to the floor
	and not to him: they lie still while the circle moves over them, so it looks as if they had been there all along.
]]

local ClientTypes = require("../../../ClientTypes")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pool = require("../../../Fx/Pool")
local RunService = game:GetService("RunService")
local Trove = require("@game/ReplicatedStorage/Shared/Vendor/Trove")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body
type Floor = { Radius: number, Now: number, Maid: ClientTypes.Maid }

local BOARD = 1.25 -- studs wide
local GAP = 0.05
local LIFT = 0.06
local FADED = 0.55 -- share of the circle once the domain begins to find him
local SEAM = Look.Wood:Lerp(Look.Ink, 0.55)

local floors: { [Body]: Floor } = {}

local function draw(body: Body, floor: Floor, boards: { BasePart }, dt: number)
	floor.Now += (floor.Radius - floor.Now) * (1 - math.exp(-9 * dt))
	local feet = Hands.feet(body)
	local first = math.ceil((feet.X - floor.Now) / BOARD - 0.5)
	for i, board in boards do
		local index = first + i - 1
		local x = (index + 0.5) * BOARD
		local out = x - feet.X
		local half = floor.Now ^ 2 - out ^ 2
		if half <= 0.02 then
			board.CFrame = Pool.Away
		else
			half = math.sqrt(half)
			board.Size = Vector3.new(BOARD - GAP, 0.08, half * 2)
			board.CFrame = CFrame.new(x, feet.Y + LIFT, feet.Z)
			board.Color = Look.Wood:Lerp(SEAM, (index * 7 % 5) * 0.09)
		end
	end
end

local function plainFloor(cue: Cue)
	local body = cue.Body
	local old = floors[body]
	if old then
		old.Maid:Clean()
	end
	local radius: number = cue.Data.Radius
	local floor: Floor = { Radius = radius, Now = 0, Maid = Trove.new() :: any }
	floors[body] = floor
	local boards: { BasePart } = {}
	for i = 1, math.ceil(radius * 2 / BOARD) + 1 do
		boards[i] = Pool.take("Block", Vector3.one, Pool.Away, {
			Color = Look.Wood,
			Material = Enum.Material.WoodPlanks,
		})
	end
	floor.Maid:Add(function()
		floors[body] = nil
		for _, board in boards do
			Pool.give(board)
		end
	end)
	floor.Maid:Connect(RunService.RenderStepped, function(dt)
		if not body.Model.Parent or (floor.Radius == 0 and floor.Now < 0.2) then
			floor.Maid:Clean()
		else
			draw(body, floor, boards, dt)
		end
	end)
end

local function to(share: number): ClientTypes.Effect
	return function(cue)
		local floor = floors[cue.Body]
		if floor then
			floor.Radius *= share
		end
	end
end

return {
	PlainFloor = plainFloor,
	PlainFloorFades = to(FADED),
	PlainFloorOver = to(0),
}
