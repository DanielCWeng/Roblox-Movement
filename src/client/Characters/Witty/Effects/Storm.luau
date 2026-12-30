--!strict
-- The pawns: called with a horn, and on somebody's ankles.

local ClientTypes = require("../../../ClientTypes")
local Company = require("../Company")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Paint = require("../Paint")
local Pieces = require("../../../Model/Pieces")
local Pool = require("../../../Fx/Pool")
local Sounds = require("../../../Sound/Sounds")
local StormPawn = require("../StormPawn")

type Cue = ClientTypes.Cue

local random = Random.new()

------------------------------------------------------------------------------------------------
-- The horn
------------------------------------------------------------------------------------------------

local WEDGE = 9 -- studs in front of him where they come up

local function pawnStorm(cue: Cue)
	local body = cue.Body
	local contact = if cue.Move then cue.Move.Startup else 16
	local horn = Pieces.piece("Pawn", 1.7, { Color = Paint.Bone, Trim = Paint.Leaf, Detail = 0.5 })
	horn.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(horn)
	cue.Maid:Add(Hands.draw(body, contact + 13, function(frame)
		local head = Hands.limb(body, "Head").CFrame
		local blown = if frame > contact then 1 + 0.16 * math.abs(math.sin((frame - contact) * 0.9)) else 1
		-- His mouth on the pawn's head; the foot is the bell.
		local mouth = head * CFrame.new(0, -0.28, -0.62) * CFrame.Angles(math.rad(12), 0, 0)
		horn:PivotTo(
			if frame < 4 or frame > contact + 10
				then Pool.Away
				else mouth * CFrame.new(0, 0, -1.55 * blown) * CFrame.Angles(math.pi / 2, 0, 0)
		)
	end))
	local look = Paint.flat(body.Root.CFrame.LookVector)
	local feet = Hands.feet(body)
	cue:Wait(6)
	cue.Maid:Add(Fx.square(CFrame.lookAlong(feet + look * WEDGE / 2, look), 7, (contact - 6) / 60, Paint.Green, {
		Depth = WEDGE,
	}))
	cue:Wait(contact - 6)
	local mouth = Hands.limb(body, "Head").CFrame * CFrame.new(0, -0.2, -2.4)
	for i = 0, 2 do
		Fx.ring(CFrame.lookAlong(mouth.Position + look * i * 1.8, look), 3.5 + i * 2, 0.18 + 0.05 * i, Paint.Green)
	end
	Fx.dust(feet + look * 3, 4)
end

------------------------------------------------------------------------------------------------
-- One of them
------------------------------------------------------------------------------------------------

local LEAP = 0.32 -- seconds of a jump at an ankle
local STEP = 1.5 -- radians per stud

local function stormPawn(cue: Cue)
	local height = cue.Data.Height or 2.4
	local pawn = StormPawn.new(height, cue.Detail)
	cue.Maid:Add(pawn.Model)
	local age, walked, last = 0, random:NextNumber(0, 6), cue.At.Position
	local leapt, salutes, hurt = -1, false, 0
	local own = random:NextNumber(0.92, 1.08)
	local isHere = Company.keep(cue.Body, pawn.Model)
	Fx.squares(CFrame.lookAlong(cue.At.Position, Vector3.yAxis), 3, 7, Paint.Green)
	cue.Data.Said(function(name: string)
		if name == "PawnJump" then
			leapt = age
			Sounds.play("PawnJump", cue.At.Position, { Character = "Witty" })
		elseif name == "PawnSalute" then
			salutes, leapt = true, -1
		else
			hurt = age
		end
	end)
	cue.Data.Each(function(at: CFrame, dt: number)
		age += dt
		if not isHere(at.Position) then
			return
		end
		local moved = (at.Position - last) * Vector3.new(1, 0, 1)
		last = at.Position
		walked += moved.Magnitude * STEP * own
		local speed = if dt > 0 then moved.Magnitude / dt else 0
		local running = math.clamp(speed / 10, 0, 1)
		local born = Paint.over(age / 0.22)
		local feet = at * CFrame.new(0, (math.min(1, born) - 1) * height, 0)
		if leapt >= 0 then
			local u = (age - leapt) / LEAP
			if u < 1 then
				pawn:Pose(feet, { Hop = math.sin(u * math.pi) * 2.4, Pitch = 30 - 70 * u, Swing = 0.7 * (0.5 - u) })
			else
				-- Holding on, shaking with effort.
				local shake = math.sin(age * 34 + walked)
				pawn:Pose(feet * CFrame.new(0, 0.5, 0), {
					Pitch = -24 + 3 * shake,
					Roll = 7 * shake,
					Swing = 0.25 * shake,
				})
			end
			return
		end
		local flinch = math.max(0, 1 - (age - hurt) * 5) * (if hurt > 0 then 1 else 0)
		pawn:Pose(feet, {
			Step = walked,
			Reach = 0.55 * running,
			Hop = math.abs(math.sin(walked)) * 0.4 * running,
			Pitch = if salutes then -16 * math.abs(math.sin(age * 9)) else -13 * running,
			Roll = 9 * math.sin(walked) * running + 20 * flinch,
			Swing = 0.35 * math.cos(walked * 2) * running,
		})
	end)
end

local function stormPawnEnd(cue: Cue)
	local reason = cue.Data.Reason
	local at = cue.At.Position + Vector3.new(0, 1.2, 0)
	if reason == "Home" or reason == "Time" then
		Fx.squares(CFrame.lookAlong(at, Vector3.yAxis), 3, 6, Paint.Green)
		return
	end
	-- One good hit and it is paper.
	Fx.squares(CFrame.lookAlong(at, Vector3.yAxis), 7, 13, Paint.Bone)
	Fx.star(at, 2, Paint.Green)
	Sounds.play("PawnPops", at, { Character = "Witty" })
end

return {
	PawnStorm = pawnStorm,
	StormPawn = stormPawn,
	StormPawnEnd = stormPawnEnd,
}
