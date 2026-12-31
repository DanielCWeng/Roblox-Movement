--!strict
--[[
	SharedEffects: what a move looks like if its character brings nothing of their own.
	The same names and the same kind of functions as in client/Characters/<Id>/Effects.luau: a good place to copy from.
]]

local Build = require("../Model/Build")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Doubles = require("../Scenes/Doubles")
local Fx = require("../Fx/Fx")
local Pieces = require("../Model/Pieces")
local Pool = require("../Fx/Pool")
local Swings = require("./Swings")

type Cue = ClientTypes.Cue

local COLORS = Config.Art.Colors
local IVORY = Build.rgb(COLORS.Ivory)
local TRAIL_SECONDS = 0.14
local LEAD = 5 -- frames before the contact at which the ribbon begins

local function main(cue: Cue): Color3
	return Build.rgb(cue.Body.Character.Colors.Main)
end

-- A ribbon behind a hand or foot, from shortly before the contact to the end of the active frames.
local function swing(limbs: { string }, wide: number): ClientTypes.Effect
	return function(cue)
		local move = cue.Move
		if not move then
			return
		end
		cue:Wait(math.max(0, move.Startup - LEAD))
		for _, name in limbs do
			local limb = cue.Body.Model:FindFirstChild(name) :: BasePart?
			if limb then
				Fx.trail(
					limb,
					Vector3.new(0, -wide / 2, 0),
					Vector3.new(0, wide / 2, 0),
					main(cue),
					TRAIL_SECONDS,
					cue.Maid
				)
			end
		end
	end
end

-- The arc of a punch, in the character's own two colours.
local function arc(...: Swings.Cut): ClientTypes.Effect
	local cuts = { ... }
	return function(cue)
		Swings.strike({
			Color = main(cue),
			Core = IVORY,
			Awake = Build.rgb(cue.Body.Character.Colors.Accent),
			Radius = 4.8,
			Width = 1.2,
			Seconds = 0.18,
		}, table.unpack(cuts))(cue)
	end
end

local function downslam(cue: Cue)
	local victim = cue.Victim
	if victim then
		local floor = victim.Root.Position - Vector3.new(0, 2.8, 0)
		Fx.crack(floor, 5)
		Fx.ring(Fx.down(floor + Vector3.new(0, 0.3, 0)), 11, 0.25, main(cue))
		Fx.dust(floor, 5)
	end
end

-- The second jump of whoever has none of their own: a square of the board that is there for one step.
local function airJump(cue: Cue)
	local feet = cue.At.Position
	Fx.ring(Fx.down(feet), 5, 0.22, main(cue))
	Fx.squares(CFrame.lookAlong(feet, -Vector3.yAxis), 5, 9, main(cue))
end

-- A pawn that flies end over end: for shots without a Look of their own. Data.Each is called with the place in every frame.
local function shot(cue: Cue)
	local pawn = Pieces.piece("Pawn", 1.6, { Color = main(cue) })
	pawn.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(pawn)
	local spin = 0
	cue.Data.Each(function(at: CFrame, dt: number)
		spin += dt * 14
		pawn:PivotTo(at * CFrame.Angles(-spin, 0, 0) * CFrame.new(0, -0.8, 0))
	end)
end

local function shotEnd(cue: Cue)
	Fx.squares(cue.At, 8, 14, main(cue))
end

-- A pawn as high as the minion, hopping along.
local function minion(cue: Cue)
	local height = cue.Data.Height or 3
	local pawn = Pieces.piece("Pawn", height, { Color = main(cue) })
	pawn.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(pawn)
	local walked, last = 0, cue.At.Position
	cue.Data.Each(function(at: CFrame)
		walked += (at.Position - last).Magnitude
		last = at.Position
		pawn:PivotTo(at * CFrame.new(0, math.abs(math.sin(walked * 1.2)) * 0.5 - height / 2, 0))
	end)
end

-- A square under the feet for as long as the status lasts. The signs over the health bar belong to the interface.
local function mark(color: { number }): ClientTypes.Effect
	return function(cue)
		local body = cue.Body
		local bars: { BasePart } = {}
		local folder = Instance.new("Folder")
		folder.Name = "Status"
		folder.Parent = workspace:FindFirstChild("Effects")
		cue.Maid:Add(folder)
		for i = 1, 4 do
			local bar = Build.part(
				"Block",
				Vector3.new(3.4, 0.08, 0.22),
				CFrame.identity,
				Build.rgb(color),
				{ Material = Enum.Material.Neon }
			)
			bar.Anchored = true
			bar.Parent = folder
			bars[i] = bar
		end
		cue.Data.Each(function()
			-- Not in a cutscene, where somebody else plays the part of this body.
			local isCovered = Doubles.isCovered(body)
			local feet = if isCovered then Pool.Away else CFrame.new(body.Root.Position - Vector3.new(0, 2.9, 0))
			for i, bar in bars do
				bar.CFrame = feet * CFrame.Angles(0, math.rad(90 * i), 0) * CFrame.new(0, 0, 1.6)
			end
		end)
	end
end

-- Four squares in a row before the feet that go over and under each other, and never lie as they lay before.
local ROW_STEP, ROW_AHEAD = 0.8, 2.3
local PASS_SECONDS = 0.5
local ROWS = { { 1, 2, 3, 4 }, { 3, 1, 4, 2 }, { 4, 3, 2, 1 }, { 2, 4, 1, 3 } }
local function shuffled(cue: Cue)
	local body = cue.Body
	local tiles: { BasePart } = {}
	local folder = Instance.new("Folder")
	folder.Name = "Status"
	folder.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(folder)
	for i = 1, 4 do
		local tile = Build.part(
			"Block",
			Vector3.new(0.66, 0.1, 0.66),
			CFrame.identity,
			Build.rgb(if i % 2 == 0 then COLORS.Sky else COLORS.Ivory),
			{ Material = Enum.Material.Neon }
		)
		tile.Anchored = true
		tile.Parent = folder
		tiles[i] = tile
	end
	local passed = 0
	cue.Data.Each(function(_, dt: number?)
		passed += dt or 1 / 60
		local row = passed // PASS_SECONDS
		local share = math.min(1, (passed / PASS_SECONDS - row) * 1.5)
		share = share * share * (3 - 2 * share)
		local from, to = ROWS[row % #ROWS + 1], ROWS[(row + 1) % #ROWS + 1]
		local feet = if Doubles.isCovered(body)
			then Pool.Away
			else CFrame.lookAlong(
				body.Root.Position - Vector3.new(0, 2.85, 0),
				Vector3.new(body.Root.CFrame.LookVector.X, 0, body.Root.CFrame.LookVector.Z)
			)
		for i, tile in tiles do
			local a, b = table.find(from, i) :: number, table.find(to, i) :: number
			local hop = math.sin(share * math.pi) * (if b > a then 1 else 0.35)
			tile.CFrame = feet * CFrame.new((a + (b - a) * share - 2.5) * ROW_STEP, hop, -ROW_AHEAD)
		end
	end)
end

return {
	M1_1 = Swings.with(swing({ "LeftHand" }, 0.9), arc({ Up = 0.8, Roll = -14, From = 105, To = -20 })),
	M1_2 = Swings.with(swing({ "RightHand" }, 0.9), arc({ Up = 0.8, Roll = 14, From = -105, To = 20 })),
	M1_3 = Swings.with(swing({ "LeftHand" }, 1.1), arc({ Up = 0.7, Roll = -8, From = 115, To = -75, Width = 1.4 })),
	M1_4 = Swings.with(
		swing({ "RightHand", "LeftHand" }, 1.1),
		arc(
			{ Up = 0.6, Roll = 22, From = -110, To = 0, Radius = 5.4, Width = 1.5 },
			{ Up = 0.6, Roll = -22, From = 110, To = 0, Radius = 5.4, Width = 1.5 }
		)
	),
	M1_Uppercut = Swings.with(
		swing({ "RightHand" }, 1.3),
		arc({ Up = 0.6, Roll = 112, From = 80, To = -115, Radius = 5.4, Width = 1.5, Seconds = 0.22 })
	),
	M1_Downslam = Swings.with(
		swing({ "RightHand", "LeftHand" }, 1.3),
		arc({ Up = 0.2, Roll = 76, From = -150, To = 75, Radius = 5.4, Width = 1.6, Seconds = 0.22 })
	),
	M1_DownslamHit = downslam,
	DashStrike = Swings.with(
		swing({ "RightHand" }, 1.3),
		arc({ Up = 0.6, Roll = 10, From = -110, To = 50, Radius = 5.2, Width = 1.5 })
	),

	AirJump = airJump,

	Shot = shot,
	ShotEnd = shotEnd,
	Minion = minion,

	StatusZugzwang = mark(COLORS.Ivory),
	StatusPinned = mark(COLORS.Brass),
	StatusTilted = mark(COLORS.Flag),
	StatusSlowed = mark(COLORS.Sky),
	StatusMisfire = mark(COLORS.Ink),
	StatusTraded = mark(COLORS.Maple),
	StatusShuffled = shuffled,
} :: { [string]: ClientTypes.Effect }
