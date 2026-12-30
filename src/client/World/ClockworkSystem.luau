--!strict
--[[
	ClockworkSystem: moves what the clock drives in Flagfall Tower: hands, flag, gears, pendulum, weights. Owner: MAP.
	Everything follows shared/Core/Clockwork, so that what one sees is what the server judges.
]]

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Clockwork = require("@game/ReplicatedStorage/Shared/Core/Clockwork")
local Config = require("@game/ReplicatedStorage/Shared/Config")

type Bench = Bench.Bench
type Hand = { Part: BasePart, Out: number }
type Dial = { At: CFrame, Shows: string, Hands: { Hand }, Flag: BasePart? }
type Gear = { Model: Model, At: CFrame, Speed: number }

local PLAN = Config.Place
local TOWER = CFrame.new(PLAN.Districts.ClockTower.At[1], 0, PLAN.Districts.ClockTower.At[2])
local DRAWN: Bench.Options = { Drawn = true, Shadow = false }
local FAR = 420 -- studs from which nobody sees a hand move
local DAY = 12 * 60 * 60

local folder: Folder
local dials: { Dial } = {}
local gears: { Gear } = {}
local bob: { { Part: BasePart, At: CFrame } } = {}
local weights: { { Model: Model, At: CFrame, Side: number } } = {}

------------------------------------------------------------------------------------------------
-- Making it
------------------------------------------------------------------------------------------------

-- A dial lies on its side: its axis is x. Hands turn around the axis that looks out of the face.
local function dress(ring: BasePart)
	local size = PLAN.Tower.DialWidth
	local out = ring.CFrame.RightVector
	if out:Dot(ring.Position - (TOWER.Position + Vector3.new(0, ring.Position.Y, 0))) < 0 then
		out = -out
	end
	local at = CFrame.lookAlong(ring.Position + out * 0.7, out)
	local bench = Bench.new(folder, at, 1)
	local function hand(long: number, wide: number, paint: string, depth: number): Hand
		local part = bench:block(Vector3.new(wide, long, 0.16), CFrame.identity, paint, DRAWN)
		return { Part = part, Out = depth }
	end
	local dial: Dial = { At = at, Shows = ring.Name, Hands = {} }
	if ring.Name == "Time" then
		dial.Hands = { hand(size * 0.28, 0.9, "Ebony", 0), hand(size * 0.42, 0.6, "Ebony", -0.15) }
	else
		dial.Hands = { hand(size * 0.42, 0.6, "Ebony", 0) }
		dial.Flag = bench:block(Vector3.new(3.4, 1.6, 0.14), CFrame.identity, "Flag", DRAWN)
	end
	bench:rod(1.3, Vector3.new(0, 0, 0.1), Vector3.new(0, 0, -0.4), "Brass", DRAWN)
	table.insert(dials, dial)
end

local function gear(at: CFrame, width: number, speed: number)
	local bench = Bench.new(folder, at, 1):model("Gear")
	local teeth = math.max(8, math.round(width))
	bench:rod(width, Vector3.new(0, 0, 0.4), Vector3.new(0, 0, -0.4), "Brass", DRAWN)
	bench:rod(width * 0.7, Vector3.new(0, 0, 0.5), Vector3.new(0, 0, -0.5), "Brass-", DRAWN)
	bench:rod(width * 0.2, Vector3.new(0, 0, 0.7), Vector3.new(0, 0, -0.7), "Walnut--", DRAWN)
	for i = 1, teeth do
		bench:block(
			Vector3.new(width * 0.13, width * 0.13, 0.7),
			CFrame.Angles(0, 0, i / teeth * 2 * math.pi) * CFrame.new(0, width * 0.53, 0),
			"Brass",
			DRAWN
		)
	end
	table.insert(gears, { Model = bench.Folder :: Model, At = at, Speed = speed })
end

local function pendulum()
	local rule = PLAN.Pendulum
	local bench = Bench.new(folder, TOWER * CFrame.new(0, rule.Pivot, 0), 1)
	local metal: Bench.Options = { Drawn = true, Material = Enum.Material.Metal }
	local function hang(part: BasePart)
		table.insert(bob, { Part = part, At = bench.Origin:ToObjectSpace(part.CFrame) })
	end
	hang(bench:stand(0.5, rule.Length, 0.5, 0, -rule.Length, 0, "Brass-", metal))
	hang(bench:rod(5.6, Vector3.new(0, -rule.Length, 0.7), Vector3.new(0, -rule.Length, -0.7), "Brass", metal))
	hang(bench:rod(4.2, Vector3.new(0, -rule.Length, 0.8), Vector3.new(0, -rule.Length, -0.8), "Brass+", metal))
	hang(bench:rod(1.2, Vector3.new(0, -rule.Length, 0.95), Vector3.new(0, -rule.Length, -0.95), "Flag-", metal))
end

local function weight(item: Instance)
	local model = item :: Model
	table.insert(weights, { Model = model, At = model:GetPivot(), Side = model:GetAttribute("Side") :: number })
end

------------------------------------------------------------------------------------------------
-- Moving it
------------------------------------------------------------------------------------------------

local function turnHands(now: number, ride: Clockwork.Ride)
	local date = os.date("*t")
	local time = date.hour * 3600 + date.min * 60 + date.sec
	for _, dial in dials do
		for i, hand in dial.Hands do
			local share = if dial.Shows == "Express"
				then math.clamp(1 - ride.Until / PLAN.Express.EverySeconds, 0, 1)
				elseif i == 1 then time % DAY / DAY
				else time % 3600 / 3600
			-- We look at it from outside, where clockwise is a turn to the right.
			hand.Part.CFrame = dial.At
				* CFrame.Angles(0, 0, -share * 2 * math.pi)
				* CFrame.new(0, hand.Part.Size.Y * 0.4, hand.Out)
		end
		if dial.Flag then
			-- The flag lies on the hand in its last quarter and falls when the Express comes.
			local lifted = if ride.Running then 0 else math.clamp(1 - ride.Until / 8, 0, 1)
			dial.Flag.CFrame = dial.At
				* CFrame.new(0, PLAN.Tower.DialWidth / 2 - 0.4, -0.3)
				* CFrame.Angles(0, 0, math.rad(-90 + 90 * lifted))
				* CFrame.new(-1.6, 0, 0)
		end
	end
end

local function step()
	local eye = workspace.CurrentCamera.CFrame.Position
	if ((eye - TOWER.Position) * Vector3.new(1, 0, 1)).Magnitude > FAR then
		return
	end
	local now = workspace:GetServerTimeNow()
	turnHands(now, Clockwork.express(now))
	local swing = TOWER * CFrame.new(0, PLAN.Pendulum.Pivot, 0) * CFrame.Angles(0, 0, Clockwork.pendulum(now))
	for _, one in bob do
		one.Part.CFrame = swing * one.At
	end
	for _, one in gears do
		one.Model:PivotTo(one.At * CFrame.Angles(0, 0, now % 3600 * one.Speed))
	end
	local plan = PLAN.TowerWeights
	local share = Clockwork.weight(now)
	for _, one in weights do
		local up = if one.Side > 0 then share else 1 - share
		local pivot = one.At.Position
		one.Model:PivotTo(CFrame.new(pivot.X, plan.Low + (plan.High - plan.Low) * up, pivot.Z))
	end
end

return {
	start = function()
		folder = Instance.new("Folder")
		folder.Name = "Clockwork"
		folder.Parent = workspace
		pendulum()
		for side = -1, 1, 2 do
			local face = TOWER * CFrame.Angles(0, if side > 0 then math.pi else 0, 0)
			gear(face * CFrame.new(-11, 36, -13.6), 6, 0.35)
			gear(face * CFrame.new(-6.8, 33.4, -13.6), 4, -0.525)
			gear(TOWER * CFrame.new(side * 6, 30, -9.4), 9, 0.2 * side)
		end
		for _, tag in { { "Dial", dress }, { "TowerWeight", weight } } :: { { any } } do
			CollectionService:GetInstanceAddedSignal(tag[1]):Connect(tag[2])
			for _, item in CollectionService:GetTagged(tag[1]) do
				tag[2](item)
			end
		end
		RunService.PreSimulation:Connect(step)
	end,
}
