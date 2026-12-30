--!strict
-- Standing Ovation, shot by shot. docs/v3/scenes/fischer.md. The thrown queen is in the world; the hall is only on the photograph.

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Look = require("../Look")
local People = require("./People")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local Props = require("./Props")
local Quality = require("../../../Fx/Quality")
local Spot = require("./Spot")

type Stage = ClientTypes.Stage
type Body = ClientTypes.Body

local PHOTO = "Finisher"
local QUEEN = 5.2 -- studs: as tall as a man
local TARGET = 22 -- studs she flies in the scene
local STUCK = Build.turn(-24, 30, 10) -- how she stands in the floor
local COATS = {
	Color3.fromRGB(52, 48, 44),
	Color3.fromRGB(64, 58, 52),
	Color3.fromRGB(44, 42, 42),
	Color3.fromRGB(74, 66, 58),
}
local LIGHT_COAT = Color3.fromRGB(226, 212, 188) -- the one who gets up first

local function photograph(stage: Stage)
	if stage.Close and not stage.Memory.Photo then
		stage.Memory.Photo = true
		Fx.tint(PHOTO, { Saturation = -0.82, Contrast = 0.12, TintColor = Color3.fromRGB(255, 241, 218) }, 0.05)
		stage.SceneMaid:Add(function()
			Fx.tint(PHOTO, nil, 0.3)
		end)
	end
end

local function makeQueen(stage: Stage, maid: ClientTypes.Maid): Model
	local queen = Pieces.piece("Queen", QUEEN, { Color = Look.Ivory, Trim = Look.Leather })
	queen:PivotTo(Pool.Away)
	queen.Parent = stage.Folder
	maid:Add(queen)
	return queen
end

-- Crown first.
local function flying(at: Vector3, way: Vector3): CFrame
	return CFrame.lookAlong(at, way) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.new(0, -QUEEN * 0.5, 0)
end

local LEAVES, LANDS = 0.62, 0.86 -- seconds: out of his hand, into the floor

local function theQueen(stage: Stage)
	photograph(stage)
	stage:Slow(LEAVES - 0.14, 0.26, 0.14)
	stage:Impact(LANDS, Impacts.queen(Vector3.new(1.9, 1, -TARGET)))
	Props.dress(stage, 1, stage.Cast[1] ~= nil and not (stage.Cast[1] :: Body).Model:GetAttribute("Awake"))
	stage:World("Hall")
	stage:Strike(1, "SpearThrow", LEAVES, { Fade = 0 })
	stage:Rim(1, Look.White, { Side = 1, To = LEAVES + 0.12 })
	stage:Rim(2, Look.White, { Side = 1, At = LEAVES + 0.12 })
	stage:Whip(LEAVES, 0.18, 0)
	stage:Shake(LANDS, Vector3.new(0, 0.6, 0), 0.3, 3)
	Spot.fill(stage, Vector3.new(6, 8, -4), 1)
	Spot.fill(stage, Vector3.new(4, 8, -16), 1)
	stage:Pose(2, "Stare", { Speed = 0.5 })
	stage:Sound("SceneAir", LEAVES - 0.05)
	stage:Swell(0, LEAVES - 0.14)
	stage:Blow("SceneQueen", LANDS)
	local queen = makeQueen(stage, if stage.Close then stage.Maid else stage.SceneMaid)
	local victim = stage.Cast[2]
	local thrower = stage.Cast[1]
	local landed = false
	stage:Each(function(t)
		local from, to = stage.Origin * Vector3.new(1.5, 5, 0), stage.Origin * Vector3.new(1.9, 1.6, -TARGET)
		if not stage.Close and victim and thrower then
			-- In the world: from him to wherever they really are.
			from = thrower.Root.CFrame * Vector3.new(1.4, 2.2, -1)
			to = victim.Root.Position + Vector3.new(0, -1.4, 0) + thrower.Root.CFrame.RightVector * 1.6
		end
		local u = Look.share(t, LEAVES, LANDS)
		if t < LEAVES then
			-- Over his shoulder, point first.
			local hand = if thrower then thrower.Model:FindFirstChild("RightHand") :: BasePart? else nil
			queen:PivotTo(if hand then flying(hand.Position + Vector3.new(0, 0.6, 0), (to - from).Unit) else Pool.Away)
		elseif u < 1 then
			local at = from:Lerp(to, u) + Vector3.new(0, 1.6 * u * (1 - u), 0)
			queen:PivotTo(flying(at, (to - from).Unit + Vector3.new(0, -0.35 * u ^ 3, 0)))
		elseif not landed then
			landed = true
			queen:PivotTo(CFrame.new(to.X, to.Y - 1.9, to.Z) * stage.Origin.Rotation * STUCK)
			Fx.crack(to, 8)
			Fx.debris(to, 16, 26)
			Fx.dust(to, 6)
		end
	end)
end

type Seat = { Guest: People.Guest, At: CFrame, First: boolean, Claps: number, Index: number }

-- Rows of seats, one behind the other and each a step higher. Seen from the front row's middle: number 0 of row 1.
local function audience(stage: Stage, middle: CFrame): { Seat }
	local detail = Quality.limits().Detail
	local seats: { Seat } = {}
	for row = 1, if detail >= 1 then 3 else 2 do
		local half = 4 + row
		for k = -half, half do
			local first = row == 1 and k == 0
			local coat = if first then LIGHT_COAT else COATS[(k * 3 + row * 5) % #COATS + 1]
			table.insert(seats, {
				Guest = People.guest(stage.Folder, stage.Maid, coat, Color3.fromRGB(58, 44, 36)),
				At = middle * CFrame.new(k * 2.6 + (row % 2) * 1.3 - 1.3, (row - 1) * 1.1, (row - 1) * 3.2),
				First = first,
				Claps = (k * 0.37 + row * 0.61) % 1,
				Index = math.abs(k) + row * 1.5,
			})
		end
	end
	return seats
end

local CLAPS_A_SECOND = 5.5

local function handsAt(t: number, phase: number): number
	return 0.75 * math.abs(math.sin((t * CLAPS_A_SECOND + phase) * math.pi))
end

local ONE_STANDS, ONE_CLAPS, ALL_STAND = 0.3, 0.62, 0.98 -- seconds

local function onePersonStands(stage: Stage)
	photograph(stage)
	stage:World("Hall")
	stage:Pose(1, "Waits")
	stage:Pose(2, "GuardBreak", { From = 0.55, Speed = 0.25 })
	Spot.fill(stage, Vector3.new(-2, 7, -1), 0.8)
	Spot.fill(stage, Vector3.new(0, 7, -13), 1)
	stage:Rim(2, Look.White, { Side = -1 })
	Air.motes(
		stage,
		Vector3.new(0, 5, -8),
		Vector3.new(16, 9, 18),
		{ Color = Look.Paper, Size = 0.1, Count = 50, Wind = Vector3.new(0.3, -0.2, 0.2) }
	)
	if not stage.Close then
		return
	end
	stage:Sound("SceneClap", ONE_CLAPS)
	stage:Sound("SceneClap", ONE_CLAPS + 0.18)
	stage:Sound("SceneClap", ONE_CLAPS + 0.36)
	stage:Sound("SceneHall", ALL_STAND + 0.1)
	local queen = makeQueen(stage, stage.Maid)
	queen:PivotTo(stage.Origin * CFrame.new(7, -0.9, -10.4) * STUCK)
	Fx.crack(stage.Origin * Vector3.new(7, 0, -10.4), 6)
	-- They look at him, and he is where the camera is.
	local seats = audience(stage, stage.Origin * CFrame.new(0, 0, -17) * CFrame.Angles(0, math.pi, 0))
	stage:Each(function(t)
		for _, seat in seats do
			local starts = if seat.First then ONE_STANDS else ALL_STAND + 0.035 * seat.Index
			local claps = if seat.First then ONE_CLAPS else starts + 0.16
			local up = Look.smooth(Look.share(t, starts, starts + 0.22))
			seat.Guest.Place(seat.At, up, if t >= claps then handsAt(t, seat.Claps) else nil)
		end
	end)
end

local function heNods(stage: Stage)
	photograph(stage)
	Props.dress(stage, 1, stage.Cast[1] ~= nil and not (stage.Cast[1] :: Body).Model:GetAttribute("Awake"))
	stage:World("Hall")
	stage:Pose(1, "Nods", { Speed = 0.8 })
	Spot.fill(stage, Vector3.new(-3, 6.5, -6), 1)
	stage:Rim(1, Look.White, { Side = 1 })
	stage:Focus(6, 3, 0.55)
	Air.motes(
		stage,
		Vector3.new(0, 5, 2),
		Vector3.new(12, 8, 12),
		{ Color = Look.Paper, Size = 0.09, Wind = Vector3.new(0.3, -0.4, 0) }
	)
	if not stage.Close then
		return
	end
	stage:Sound("SceneHall")
	stage:Sound("SceneStop", stage.Seconds - 0.05)
	local seats = audience(stage, stage.Origin * CFrame.new(0, 0, 12))
	stage:Each(function(t)
		for _, seat in seats do
			seat.Guest.Place(seat.At, 1, handsAt(t, seat.Claps))
		end
	end)
end

local function handBack(stage: Stage)
	stage:Pose(1, "LooksAtWatch")
end

return {
	["The queen"] = theQueen,
	["One person stands"] = onePersonStands,
	["He nods"] = heNods,
	["Hand back"] = handBack,
}
