--!strict
-- Half an Hour Late, shot by shot. The arrows are in the world for everybody.

local Build = require("../../../Model/Build")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Fx = require("../../../Fx/Fx")
local Look = require("../Look")
local Pieces = require("../../../Model/Pieces")
local Props = require("./Props")

type Stage = ClientTypes.Stage

local MINT, AMBER, PAPER, NIGHT = Look.Mint, Look.Amber, Look.Paper, Look.Night
local WOOD, STEEL = Color3.fromRGB(126, 92, 66), Color3.fromRGB(150, 160, 170)
local ARROWS, EVERY = 15, 0.03 -- one after another
local FAN = math.rad(150)
local ARROWS_STAY = 1

-- Everything waits for him; only his clock doesn't.
local function noShow(stage: Stage)
	stage:World("Round")
	stage:Pose(1, "HereHeComes")
	stage:Sound("SceneRoom")
	stage:Sound("SceneTick", 0.4)
	if not stage.Close then
		return
	end
	local function put(size: Vector3, at: CFrame, color: Color3)
		local part = Build.part("Block", size, stage.Origin * at, color, { Anchored = true })
		part.Parent = stage.Folder
		stage.Maid:Add(part)
	end
	put(Vector3.new(5.4, 0.24, 3), CFrame.new(0, 2.7, -1), WOOD)
	for side = -1, 1, 2 do
		for deep = -1, 1, 2 do
			put(Vector3.new(0.24, 2.6, 0.24), CFrame.new(side * 2.4, 1.3, -1 + deep * 1.2), NIGHT)
		end
	end
	local board = Pieces.prop("Board", 2.5, { Color = WOOD, Trim = STEEL })
	board:PivotTo(stage.Origin * CFrame.new(0.5, 2.82, -1))
	local chair = Pieces.prop("Chair", 4.4, { Color = NIGHT, Trim = STEEL })
	chair:PivotTo(stage.Origin * CFrame.new(0.4, 0, 2.2) * Build.turn(0, 14, 0))
	for _, prop in { board, chair } do
		prop.Parent = stage.Folder
		stage.Maid:Add(prop)
	end
	-- The set-up game: nobody has moved.
	local ranks = { "Rook", "Knight", "Bishop", "Queen", "King", "Bishop", "Knight", "Rook" }
	for side = -1, 1, 2 do
		for file, kind in ranks do
			local look = { Color = if side > 0 then Color3.fromRGB(44, 52, 64) else PAPER, Trim = MINT }
			for row, name in { kind, "Pawn" } do
				local piece = Pieces.piece(name, if row == 1 then 0.5 else 0.34, look)
				local spot = CFrame.new(0.5 + (file - 4.5) * 0.269, 2.98, -1 + side * (3.5 - (row - 1)) * 0.269)
				piece:PivotTo(stage.Origin * spot)
				piece.Parent = stage.Folder
				stage.Maid:Add(piece)
			end
		end
	end
	local timer = Props.timer(5, 0.6, stage.Folder, stage.Maid, NIGHT)
	-- It stands beside the board and is turned to us.
	local at = stage.Origin * CFrame.new(-2.3, 3.32, -1.9) * Build.turn(8, -26, 0)
	stage:Each(function(t)
		timer.Show(at, if t < 0.4 then 30 else 29, if t < 0.4 then 0 else 59)
	end)
end

local function hereHeComes(stage: Stage)
	stage:World("Round")
	stage:Pose(1, "HereHeComes")
	stage:Sound("SceneSip", 0.05)
	stage:Sound("SceneStep", 0.22)
	stage:Sound("SceneStep", 0.67)
	local own = stage.Cast[1]
	if not (stage.Close and own) then
		return
	end
	Props.plain(own)
	Costume.show(own.Costume.Can, false)
	Costume.Calm(own)
	local can = Pieces.prop("Can", 0.62, { Color = AMBER, Trim = PAPER })
	local hand = own.Model:FindFirstChild("RightHand") :: BasePart?
	if hand then
		Build.attach(can, hand, CFrame.new(0, -0.42, -0.3) * Build.turn(-90, 0, 0))
	end
	stage.Maid:Add(can)
end

-- They lie on the floor for a second, for everybody: the ways he can go now.
local function fifteenArrows(stage: Stage)
	stage:Pose(1, "Sweeps")
	stage:Sound("SceneSqueaks", 0.08)
	local own = stage.Cast[1]
	if stage.Close and own then
		Costume.Calm(own)
	end
	local floor = stage.Origin * CFrame.new(0, 0.12, 0)
	local drawn = 0
	stage:Each(function(t)
		while drawn < ARROWS and t >= 0.08 + drawn * EVERY do
			drawn += 1
			local turn = FAN * (0.5 - (drawn - 1) / (ARROWS - 1))
			local way = (floor * CFrame.Angles(0, turn, 0)).LookVector
			local long = 13 + (drawn * 7 % 5) * 1.7
			local color = if drawn % 5 == 0 then AMBER elseif drawn % 2 == 0 then PAPER else MINT
			stage.SceneMaid:Add(
				Fx.arrow(floor.Position + way * 2.6, floor.Position + way * long, 0.6, ARROWS_STAY, color)
			)
			Fx.squares(CFrame.lookAlong(floor.Position + way * long, Vector3.yAxis), 2, 7, color)
		end
	end)
end

-- They run into his eyes, and the headphones go down: from now on he listens.
local function justWinning(stage: Stage)
	stage:Pose(1, "PhonesOff", { Speed = 1.15 })
	stage:Sound("ScenePhones", 0.05)
	stage:Sound("SceneBeat", 0.3)
	local own = stage.Cast[1]
	if not (stage.Close and own) then
		return
	end
	Costume.Calm(own)
	Costume.show(own.Costume.Can, false)
	Fx.tint("Scene", { Brightness = 0.07, Contrast = 0.06 }, 0)
	stage.Maid:Add(function()
		Fx.tint("Scene", nil, 0.15)
	end)
	local awake = false
	local arrows = {}
	for i = 1, ARROWS do
		arrows[i] = Look.arrow(if i % 5 == 0 then AMBER elseif i % 2 == 0 then PAPER else MINT)
		stage.Maid:Add(arrows[i].Give)
	end
	stage:Each(function(t)
		if t > 0.36 and not awake then
			-- His hair stands up and the clocks in his eyes begin.
			awake = true
			Costume.Awaken(own)
			Fx.tint("Scene", { Brightness = 0.16, Saturation = 0.2 }, 0)
			Fx.tint("Scene", { Brightness = 0.07, Contrast = 0.06 }, 0.2)
		end
		Props.phones(own, (t * 1.15 - 0.13) / 0.27)
		local eyes = stage.Origin * CFrame.new(0, 4.5, -0.7)
		for i, arrow in arrows do
			local u = math.clamp((t - i * 0.016) / 0.26, 0, 1)
			local side = if i % 2 == 0 then 1 else -1
			local from = eyes * Vector3.new(side * (1.4 + i * 0.22), ((i * 5) % 7 - 3) * 0.5, -5 + i % 3)
			local to = eyes * Vector3.new(side * 0.28, 0, 0)
			if u <= 0 or u >= 1 then
				arrow.Hide()
			else
				arrow.Place(from:Lerp(to, u ^ 1.5 * 0.8), from:Lerp(to, math.min(1, u ^ 1.5 + 0.2)), 0.07)
			end
		end
	end)
end

return {
	["No-show"] = noShow,
	["Here he comes"] = hereHeComes,
	["Fifteen arrows"] = fifteenArrows,
	["Just winning"] = justWinning,
}
