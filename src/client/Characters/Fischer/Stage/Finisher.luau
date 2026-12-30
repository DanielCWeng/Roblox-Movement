--!strict
-- Standing Ovation, shot by shot. docs/v3/scenes/fischer.md. The thrown queen is in the world; the hall is only on the photograph.

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Furniture = require("../Furniture")
local HeroHand = require("../../../Model/HeroHand")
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
local LIGHT_COAT = Color3.fromRGB(176, 162, 142) -- the one who gets up first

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

local LAST_AT = 0.32

-- His last blow: over in a third of a second, and then three pictures of it.
local function opening(stage: Stage)
	photograph(stage)
	stage:Impact(LAST_AT, Impacts.hit(1, "RightHand"))
	stage:Strike(1, "M1_4", LAST_AT, { Fade = 0, Speed = 0.8 })
	stage:Pose(2, "GuardBreak", { Fade = 0, Speed = 0.25 })
	stage:Pose(2, "Struck", { At = LAST_AT, Fade = 0, Speed = 0.7 })
	stage:Twos(0, LAST_AT - 0.06)
	stage:Rim(1, Look.White, { Side = -1 })
	stage:Rim(2, Look.Grey, { Side = 1 })
	stage:Smear(1, "RightHand", LAST_AT - 0.07, 0.13, Look.White)
	stage:Shake(LAST_AT, Vector3.new(0.45, 0.1, 0), 0.25, 4)
	stage:Sound("SceneStop", LAST_AT)
	stage:Each(function(t)
		stage:Place(2, CFrame.new(0, 0, -5.6 - 2.2 * Look.smooth((t - LAST_AT) / 0.2)) * CFrame.Angles(0, math.pi, 0))
	end)
	Air.motes(
		stage,
		Vector3.new(0, 4, -2),
		Vector3.new(10, 7, 10),
		{ Color = Look.Paper, Size = 0.08, Wind = Vector3.new(0.2, -0.3, 0) }
	)
	Air.dust(stage, LAST_AT, Vector3.new(0, 0, -5), 3.4, { Color = Look.Grey, Count = 12 })
end

local LEAVES = 0.2 -- seconds into the shot: contact of the pose

local function theQueen(stage: Stage)
	photograph(stage)
	stage:Impact(stage.Seconds - 0.19, Impacts.queen(Vector3.new(1.9, 1, -TARGET)))
	Props.dress(stage, 1, stage.Cast[1] ~= nil and not (stage.Cast[1] :: Body).Model:GetAttribute("Awake"))
	stage:World("Hall")
	stage:Pose(1, "SpearThrow")
	stage:Rim(1, Look.White, { Side = 1, To = 0.4 })
	stage:Rim(2, Look.White, { Side = 1, At = 0.4 })
	stage:Whip(LEAVES, 0.22, 0)
	stage:Shake(stage.Seconds, Vector3.new(0, 0.6, 0), 0.3, 3)
	Spot.fill(stage, Vector3.new(6, 8, -4), 1)
	Spot.fill(stage, Vector3.new(4, 8, -16), 1)
	stage:Pose(2, "Stare", { Speed = 0.5 })
	stage:Sound("SceneAir", LEAVES - 0.05)
	stage:Sound("SceneQueen", stage.Seconds - 0.05)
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
		local u = Look.share(t, LEAVES, stage.Seconds - 0.02)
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
			if not stage.Close then
				Fx.crack(to, 8)
				Fx.debris(to, 16, 26)
				Fx.dust(to, 6)
			end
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

local ONE_STANDS, ONE_CLAPS, ALL_STAND = 0.12, 0.36, 0.56 -- seconds

local function onePersonStands(stage: Stage)
	photograph(stage)
	stage:World("Hall")
	stage:Pose(1, "Waits")
	stage:Pose(2, "GuardBreak", { From = 0.55, Speed = 0.25 })
	Spot.fill(stage, Vector3.new(-2, 7, -1), 0.8)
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
	stage:Sound("SceneHall", ALL_STAND + 0.1)
	local queen = makeQueen(stage, stage.Maid)
	queen:PivotTo(stage.Origin * CFrame.new(5, -0.9, -8.6) * STUCK)
	Fx.crack(stage.Origin * Vector3.new(5, 0, -8.6), 6)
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

local TABLE = 2.1 -- studs high
local KING = 1.5
local TIPS, LIES, LETS_GO = 0.16, 0.4, 0.46

local function theKing(stage: Stage)
	photograph(stage)
	stage:World("Black")
	stage:Pose(1, "Waits")
	stage:Pose(2, "GuardBreak", { From = 0.7, Speed = 0.1 })
	if not stage.Close then
		return
	end
	stage:Focus(6.4, 2, 0.7)
	stage:Shake(LIES, Vector3.new(0, 0.05, 0), 0.15, 0.6)
	Air.motes(
		stage,
		Vector3.new(0.4, 3.5, 0),
		Vector3.new(5, 5, 5),
		{ Color = Look.Paper, Size = 0.05, Wind = Vector3.new(0.1, -0.15, 0) }
	)
	stage:Sound("SceneHallQuiet")
	stage:Sound("SceneKing", LIES - 0.03)
	Spot.fill(stage, Vector3.new(4, 6, -6), 1)
	local middle = stage.Origin * CFrame.new(0.4, 0, 0)
	Spot.new(stage.Folder, stage.Maid, { Height = 9, Radius = 3 })(middle, 1)
	local small = Furniture.table(stage.Folder, TABLE, 4.2)
	small:PivotTo(middle)
	stage.Maid:Add(small)
	local board = Pieces.prop("Board", 2.9, { Color = Look.Wood, Trim = Look.Ivory })
	board:PivotTo(middle * CFrame.new(0, TABLE, 0) * CFrame.Angles(0, 0.2, 0))
	board.Parent = stage.Folder
	stage.Maid:Add(board)
	local king = Pieces.piece("King", KING, { Color = Color3.fromRGB(66, 54, 48), Trim = Look.Ivory })
	king.Parent = stage.Folder
	stage.Maid:Add(king)
	local loser = stage.Cast[2]
	local skin = loser and loser.Model:FindFirstChild("RightHand") :: BasePart?
	local arm = loser and loser.Model:FindFirstChild("RightUpperArm") :: BasePart?
	local hand = HeroHand.new(
		if skin then skin.Color else Color3.fromRGB(226, 172, 128),
		if arm then arm.Color else Look.Grey,
		false
	)
	hand.Model:ScaleTo(0.95)
	hand.Model.Parent = stage.Folder
	stage.Maid:Add(hand.Model)
	local foot = middle * CFrame.new(0.1, TABLE + 0.26, 0) * CFrame.Angles(0, math.rad(20), 0)
	stage:Each(function(t)
		local down = Look.share(t, TIPS, LIES) ^ 1.8
		-- It falls over the edge of its own foot and rocks once.
		local rocks = math.sin(math.max(0, t - LIES) * 26) * 0.08 * math.max(0, 1 - (t - LIES) / 0.25)
		local angle = math.rad(97) * down - math.max(0, rocks)
		local edge = KING * 0.2
		local lies = foot * CFrame.new(-edge, 0, 0) * CFrame.Angles(0, 0, angle) * CFrame.new(edge, 0, 0)
		king:PivotTo(lies)
		local gone = Look.smooth(Look.share(t, LETS_GO, LETS_GO + 0.24))
		local top = (lies * CFrame.new(0, KING * 0.86, 0)).Position
		hand:Pose("Pinch", 1 - 0.8 * gone)
		-- From the right and above; the fingertips hold the king just under its cross.
		hand.Model:PivotTo(
			CFrame.new(top)
				* foot.Rotation
				* CFrame.new(1.5 * gone, 1.1 * gone, 0.4 * gone)
				* CFrame.Angles(0, math.rad(80), 0)
				* CFrame.Angles(math.rad(-28), 0, 0)
				* CFrame.new(0.1, 0.35, 1.25)
		)
	end)
end

local function heNods(stage: Stage)
	photograph(stage)
	Props.dress(stage, 1, stage.Cast[1] ~= nil and not (stage.Cast[1] :: Body).Model:GetAttribute("Awake"))
	stage:World("Hall")
	stage:Pose(1, "Nods", { Speed = 1.15 })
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
	Opening = opening,
	["The queen"] = theQueen,
	["One person stands"] = onePersonStands,
	["The king"] = theKing,
	["He nods"] = heNods,
	["Hand back"] = handBack,
}
