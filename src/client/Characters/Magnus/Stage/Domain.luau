--!strict
-- The Endgame, shot by shot. docs/v3/scenes/magnus.md

local Air = require("../../../Scenes/Air")
local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Marble = require("../Marble")
local Park = require("../World/Park")
local Pictures = require("../../../Scenes/Pictures")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local Props = require("./Props")
local Tower = require("../World/Tower")
local World = require("../World")

type Stage = ClientTypes.Stage

local SKILLS = { "Knight", "Bishop", "Rook", "Queen" } -- by button, as they hang over a head later
local WOOD, WOOD_DARK = Color3.fromRGB(150, 108, 72), Color3.fromRGB(96, 66, 44)

local function bored(stage: Stage)
	stage:Pose(1, "Bored")
	stage:Rim(1, Marble.Ivory, { Side = 1 })
	stage:Focus(7, 4, 0.5)
	stage:Grade({ Saturation = -0.35, Contrast = 0.12 })
	Air.motes(stage, Vector3.new(0, 4, 0), Vector3.new(14, 8, 12), { Wind = Vector3.new(3, 0.2, 0.5) })
	stage:Sound("SceneWind")
end

------------------------------------------------------------------------------------------------
-- The king
------------------------------------------------------------------------------------------------

local KING_TALL, HAND = 1.95, 1.5
local GRIP = Vector3.new(-0.3, -0.8, -1.02) -- between thumb and fingers of a hand that pinches, at scale 1
local PALM = Vector3.new(-0.12, 3.62, 0)
local SETS_DOWN = 0.2 -- seconds

local function theKing(stage: Stage)
	stage:World("Grey")
	stage:Pose(1, "Domain", { From = 0.7 })
	stage:Sound("SceneSet", SETS_DOWN - 0.02)
	stage:Shake(SETS_DOWN, Vector3.new(0, 0.05, 0), 0.14, 0.4)
	stage:Focus(6.6, 1.6, 0.8)
	if not stage.Close then
		return
	end
	local under, over = Props.hand(stage, HAND, true), Props.hand(stage, HAND)
	local king = Props.put(stage, Pieces.piece("King", KING_TALL, { Color = Marble.Lacquer, Trim = Marble.Gold }))
	under:Pose("Open", 1)
	over:Pose("Pinch", 1)
	local palmUp = Props.aim(Vector3.new(-0.35, -0.12, 1), -Vector3.yAxis)
	local fromAbove = Props.aim(Vector3.new(0.62, 0.72, 0.5), Vector3.new(0, 0.6, -0.8))
	stage:Each(function(t)
		local down = Props.smooth(t / SETS_DOWN)
		-- Set down first, then turned a quarter until it stands the way he likes it.
		local turn = Props.smooth((t - SETS_DOWN - 0.06) / 0.22)
		local sinks = -0.05 * down
		local foot = stage.Origin * CFrame.new(PALM + Vector3.new(0.25 * (1 - down), 0.9 * (1 - down) + sinks, 0))
		local twist = CFrame.Angles(0, math.rad(-24 + 52 * turn), 0)
		king:PivotTo(foot * twist)
		local grip = foot * CFrame.new(0, KING_TALL * 0.74, 0) * twist * fromAbove
		over.Model:PivotTo(grip * CFrame.new(-GRIP * HAND))
		under.Model:PivotTo(
			stage.Origin
				* CFrame.new(PALM + Vector3.new(0, sinks, 0))
				* palmUp
				* CFrame.new(0, 0.17 * HAND, 0.55 * HAND)
		)
	end)
end

------------------------------------------------------------------------------------------------
-- Nothing happens, and the trades
------------------------------------------------------------------------------------------------

-- Leaves that hang in the air because the wind has stopped.
local function leaves(stage: Stage)
	local random = Random.new(5)
	local parts = {}
	for i = 1, 16 do
		local at = Vector3.new(random:NextNumber(-10, 9), random:NextNumber(1.5, 13), random:NextNumber(-24, 10))
		local turn = CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), random:NextNumber(0, 6))
		parts[i] = Build.part(
			"Block",
			Vector3.new(0.5, 0.05, 0.32),
			CFrame.new(at) * turn,
			if i % 3 == 0 then Color3.fromRGB(198, 150, 82) else Color3.fromRGB(122, 158, 88)
		)
	end
	Props.put(stage, Build.model("Leaves", parts)):PivotTo(stage.Origin)
end

local function nothingHappens(stage: Stage)
	stage:World("Park")
	stage:Pose(1, "Waits")
	Props.pose(stage, "Fists")
	if stage.Close then
		leaves(stage)
	end
end

-- { share of the shot, what goes with it }: 1, 1, 2, 2, the colour, everything.
local TRADES = { { 0.07, 1 }, { 0.21, 2 }, { 0.35, 3, 4 }, { 0.5, 5, 6 } }
local PALE, BARE = 0.62, 0.84
local AS_PIECES = { "Bishop", "Pawn", "Knight", "Knight", "Rook", "Rook" }
local PIECE_TALL = { 7, 4, 12, 13, 22, 25 }
local STANDS, LEAVES = 0.075, 0.1 -- seconds: it is a piece for a moment, then it is lifted off the board

local function theTrades(stage: Stage)
	stage:World("Park")
	local pictures = Impacts.bare()
	stage:Impact(BARE * (stage.Seconds - Pictures.length(pictures)), pictures)
	stage:Pose(1, "Waits", { From = 0.5 })
	Props.pose(stage, "LookAround", { At = stage.Seconds * 0.3 })
	for _, trade in TRADES do
		stage:Sound("SceneClick", trade[1] * stage.Seconds)
	end
	stage:Sound("SceneTakes", BARE * stage.Seconds)
	if not stage.Close then
		return
	end
	leaves(stage)
	local park = assert(Park.of(stage.Folder), "his park isn't there")
	local taken: { { Piece: Model, At: Vector3, Since: number } } = {}
	local next = 1
	local bare = false
	stage:Each(function(t)
		local share = t / stage.Seconds
		while TRADES[next] and share >= TRADES[next][1] do
			for i = 2, #TRADES[next] do
				local index = TRADES[next][i]
				local at = Park.take(park, index)
				if at then
					local color = if index % 2 == 0 then Marble.Lacquer else Marble.Ivory
					local piece = Pieces.piece(AS_PIECES[index] :: any, PIECE_TALL[index], {
						Color = color,
						Trim = Marble.Gold,
						Detail = 0.6,
					})
					table.insert(taken, {
						Piece = Props.put(stage, piece),
						At = at,
						Since = TRADES[next][1] * stage.Seconds,
					})
				end
			end
			next += 1
		end
		for _, one in taken do
			local up = math.clamp((t - one.Since - STANDS) / LEAVES, 0, 1)
			one.Piece:PivotTo(
				if up >= 1
					then Pool.Away
					else CFrame.new(one.At + Vector3.new(0, 95 * up * up, 0)) * CFrame.Angles(0, 1.2, 0)
			)
		end
		if not bare and share >= BARE then
			bare = true
			Park.bare(park)
			local lying = stage.Folder:FindFirstChild("Leaves")
			if lying then
				lying:Destroy()
			end
		elseif not bare then
			Park.pale(park, Props.smooth((share - PALE) / (BARE - PALE - 0.04)))
		end
	end)
end

------------------------------------------------------------------------------------------------
-- The board
------------------------------------------------------------------------------------------------

local RISES = 0.14 -- share of the shot: he sits down first

local function theTower(stage: Stage)
	stage:Pose(1, "TakesSeat", { Speed = if stage.Short then 1.9 else 1.1 })
	Props.pose(stage, "LookUp")
	stage:Sound("SceneTower")
	stage:Rim(1, Marble.Ivory, { Side = -1 })
	-- It comes up through the floor, and the floor tells you.
	for i = 0, 7 do
		stage:Shake(
			stage.Seconds * (0.14 + 0.08 * i),
			Vector3.new(if i % 2 == 0 then 0.05 else -0.05, 0.1, 0),
			0.16,
			0.5
		)
	end
	if not stage.Close then
		return
	end
	Props.chair(stage, stage.Origin)
	local tower = World.tower(stage.Origin.Position)
	if not tower then
		return
	end
	stage.SceneMaid:Add(function()
		Tower.rise(tower, 1)
	end)
	local top = Tower.top(tower)
	local thrown = 0
	stage:Each(function(t)
		Tower.rise(tower, 0.1 + 0.9 * math.clamp((t - RISES * stage.Seconds) / (stage.Seconds * 0.64), 0, 1))
		-- What it pushes out of its way.
		if t > thrown * 0.22 and t < stage.Seconds * 0.7 then
			thrown += 1
			for side = -1, 1, 2 do
				local foot = stage.Origin * Vector3.new(side * (16 + 7 * thrown), 1, 74)
				Fx.debris(foot, 5, 46)
				Marble.dust(Vector3.new(foot.X, top.Y * 0.05, foot.Z), 5, 9)
			end
		end
	end)
end

-- Straight down on somebody who has become a pawn. The shadow lies over their own, which is why it is so black.
local PAWN_SHADOW = {
	{ 0, 0.3, 3.4, 0.9 },
	{ 0, 1, 2.8, 0.9 },
	{ 0, 1.7, 2, 1 },
	{ 0, 3.2, 1.3, 2.4 },
	{ 0, 4.5, 1.9, 0.7 },
	{ 0, 5, 2.9, 0.6 },
	{ 0, 6.7, 3.4 },
}
local LIGHT_FROM = 6 -- degrees off the line from them to him
local CELL, ITS_MIDDLE = 10, 18 -- of the square they stand on, seen from him

local function oneSquare(stage: Stage)
	stage:Pose(1, "Thinks")
	Props.pose(stage, "LookAround", { Speed = 1.2 })
	if not stage.Close then
		return
	end
	local index = Props.filmed(stage)
	local feet = CFrame.new(0, 0, -ITS_MIDDLE)
	stage:Each(function()
		stage:Place(index, feet * CFrame.Angles(0, math.pi, 0))
	end)
	local at = stage.Origin * feet
	local square = Props.put(
		stage,
		Build.model("Square", {
			Build.part("Block", Vector3.new(CELL - 0.2, 0.06, CELL - 0.2), CFrame.identity, Marble.Gold),
		})
	)
	square:PivotTo(at * CFrame.new(0, 0.02, 0))
	Props.shadow(stage, PAWN_SHADOW):PivotTo(at * CFrame.new(0, 0.07, 0) * CFrame.Angles(0, math.rad(LIGHT_FROM), 0))
end

-- Four skills, one row. The one that goes stands nearest to the box.
local ROW =
	{ Vector3.new(-3.1, 0, -14.4), Vector3.new(-4.9, 0, -14.9), Vector3.new(2.7, 0, -14.4), Vector3.new(4.5, 0, -14.9) }
local BOX = Vector3.new(-6.4, 0, -12)
local SKILL_TALL = 2.7
local FURTHER = 20 -- studs behind everybody's real place, where nothing of the fight is drawn
local SHADOW_OVER, LIFTED, FALLS, LANDS, SHUTS = 0.2, 0.3, 0.68, 0.78, 0.9 -- shares of the shot
local HAND_SHADOW = {
	{ 0, 0, 3.4, 3.2 },
	{ -1.35, -2.8, 0.75, 2.6, 5 },
	{ -0.45, -3.1, 0.75, 3.1, 2 },
	{ 0.46, -3, 0.75, 2.9, -2 },
	{ 1.35, -2.5, 0.7, 2.2, -6 },
	{ -2.2, -0.7, 0.8, 2.5, 42 },
	{ 0, 5, 2.3, 7 },
}

local function box(stage: Stage): (at: CFrame, open: number) -> ()
	local parts = { Build.part("Block", Vector3.new(3.2, 0.2, 2.2), CFrame.new(0, 0.1, 0), WOOD_DARK) }
	for side = -1, 1, 2 do
		table.insert(parts, Build.part("Block", Vector3.new(3.2, 1.3, 0.2), CFrame.new(0, 0.75, side), WOOD))
		table.insert(parts, Build.part("Block", Vector3.new(0.2, 1.3, 2.2), CFrame.new(side * 1.5, 0.75, 0), WOOD))
	end
	local crate = Props.put(stage, Build.model("Box", parts))
	local lid = Props.put(
		stage,
		Build.model("Lid", {
			Build.part("Block", Vector3.new(3.1, 0.14, 1.9), CFrame.identity, Build.lighter(WOOD, 0.12)),
			Build.part("Block", Vector3.new(0.14, 0.12, 0.9), CFrame.new(1.2, 0.1, 0), WOOD_DARK),
		})
	)
	return function(at, open)
		crate:PivotTo(at)
		lid:PivotTo(at * CFrame.new(-2.7 * open, 1.44, 0) * CFrame.Angles(0, 0, 0.12 * open))
	end
end

local function traded(stage: Stage)
	Props.pose(stage, "Stare")
	stage:Rim(2, Marble.Gold, { Side = 1 })
	stage:Shake(LANDS * stage.Seconds, Vector3.new(0, 0.12, 0), 0.2, 0.8)
	stage:Sound("SceneLift", LIFTED * stage.Seconds)
	stage:Sound("SceneBox", LANDS * stage.Seconds)
	if not stage.Close then
		return
	end
	local index, body = Props.filmed(stage)
	if not body then
		return
	end
	local around = stage.Origin * CFrame.new(0, 0, -FURTHER)
	stage:Each(function()
		stage:Place(index, CFrame.new(0, 0, -16 - FURTHER) * CFrame.Angles(0, math.pi, 0))
	end)
	local color = Build.rgb(body.Character.Colors.Main)
	local pieces = {}
	for i, kind in SKILLS do
		local piece = Pieces.piece(kind :: any, SKILL_TALL, { Color = color, Trim = Marble.Gold })
		pieces[i] = Props.put(stage, piece)
		piece:PivotTo(around * CFrame.new(ROW[i]) * CFrame.Angles(0, math.pi - 0.3, 0))
	end
	local lay = box(stage)
	local shadow = Props.shadow(stage, HAND_SHADOW)
	stage:Each(function(t)
		local share = t / stage.Seconds
		lay(
			around * CFrame.new(BOX) * CFrame.Angles(0, 0.3, 0),
			1 - Props.smooth((share - LANDS - 0.02) / (SHUTS - LANDS))
		)
		-- In over the row, stops on the one it wants, and goes with it.
		local comes = Props.out(share / SHADOW_OVER)
		local goes = Props.smooth((share - LIFTED - 0.08) / 0.3)
		shadow:PivotTo(
			around
				* CFrame.new(ROW[1] + Vector3.new(16 * (1 - comes) + 1, 0.05, 2 + 14 * goes))
				* CFrame.Angles(0, math.rad(14), 0)
		)
		if share >= LANDS then
			pieces[1]:PivotTo(Pool.Away) -- in the box, under the lid
			return
		end
		local up = Props.out((share - LIFTED) / 0.08)
		local over = Props.smooth((share - FALLS + 0.12) / 0.12)
		local fall = math.clamp((share - FALLS) / (LANDS - FALLS), 0, 1) ^ 2
		pieces[1]:PivotTo(
			around
				* CFrame.new(ROW[1]:Lerp(BOX, over) + Vector3.new(0, 2.7 * up * (1 - fall) + 0.2 * fall, 0))
				* CFrame.Angles(0, math.pi - 0.3 + 0.5 * up, 1.1 * fall)
		)
	end)
end

local function takeYourTime(stage: Stage)
	stage:Pose(1, "LooksUp")
	stage:Rim(1, Marble.Ivory, { Side = 1 })
	stage:Focus(8, 3, 0.7)
	Air.motes(
		stage,
		Vector3.new(0, 4, 0),
		Vector3.new(9, 7, 9),
		{ Wind = Vector3.new(0.1, 0.12, 0), Color = Marble.Ivory, Size = 0.08 }
	)
	stage:Sound("SceneClock")
	if stage.Close then
		Props.chair(stage, stage.Origin)
	end
end

local function handBack(stage: Stage)
	Props.noChair(stage)
end

return {
	Bored = bored,
	["The king"] = theKing,
	["Nothing happens"] = nothingHappens,
	["The trades"] = theTrades,
	["The tower"] = theTower,
	["One square"] = oneSquare,
	Traded = traded,
	["Take your time"] = takeYourTime,
	["Hand back"] = handBack,
}
