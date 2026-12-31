--!strict
-- Tal's emotes: props and sound by the emote's id. The poses are in Poses/Emotes; frames here follow their keys.

local Bubble = require("@self/Bubble")
local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local Pool = require("../../Fx/Pool")
local Props = require("./Props")

type Cue = ClientTypes.Cue

local function way(cue: Cue): CFrame
	return CFrame.lookAlong(Vector3.zero, Look.flat(cue.Body.Root.CFrame.LookVector))
end

------------------------------------------------------------------------------------------------
-- Somebody came in dark glasses so as not to see his eyes. He has some too. He has bigger ones
------------------------------------------------------------------------------------------------

local PAIRS =
	{ { From = 12, On = 24, Wide = 1.35 }, { From = 72, On = 84, Wide = 2.2 }, { From = 132, On = 144, Wide = 3.7 } }
local HEAVY, OFF, AWAY = 186, 204, 222

local function biggerGlasses(cue: Cue)
	local models = {}
	for i, pair in PAIRS do
		models[i] = Look.put(Props.glasses(pair.Wide), cue.Maid)
	end
	cue.Maid:Add(Hands.draw(cue.Body, 240, function(frame)
		local head = Hands.limb(cue.Body, "Head").CFrame
		for i, pair in PAIRS do
			local nextOne = PAIRS[i + 1]
			local over = if nextOne then nextOne.On else AWAY
			-- Each is worn a little in front of the one before.
			local worn = head * CFrame.new(0, 0.12, -0.66 - 0.06 * i)
			if frame < pair.From or frame >= over then
				models[i]:PivotTo(Pool.Away)
			elseif frame < pair.On then
				models[i]:PivotTo(way(cue) + Hands.at(cue.Body, "Right") + Vector3.new(0, 0.2, 0))
			elseif not nextOne and frame > HEAVY then
				-- They pull his head down, and then he has them in his hand.
				local slips = math.clamp((frame - HEAVY) / 8, 0, 1)
				if frame > OFF then
					models[i]:PivotTo(way(cue) + Hands.at(cue.Body, "Right") + Vector3.new(0, 0.2, 0))
				else
					models[i]:PivotTo(worn * CFrame.new(0, -0.3 * slips, -0.1) * CFrame.Angles(-0.3 * slips, 0, 0))
				end
			else
				local settles = 0.25 * math.exp(-(frame - pair.On) * 0.25)
				models[i]:PivotTo(worn * CFrame.new(0, settles, 0))
			end
		end
	end))
	local before = 0
	for i, pair in PAIRS do
		cue:Wait(pair.On - before)
		before = pair.On
		Look.sound("NiceGlasses", cue.Body.Root, { Pitch = 1.25 - 0.2 * i })
		Look.glint(Hands.limb(cue.Body, "Head").Position + way(cue).LookVector * 0.9, 0.8 + 0.5 * i, 0.3, Look.Paper)
	end
	cue:Wait(HEAVY - before)
	Look.sound("Trunk", cue.Body.Root, { Volume = 0.4, Pitch = 1.6 })
	cue:Wait(AWAY - HEAVY)
	Look.puff(Hands.at(cue.Body, "Right"), 1.6, 0.35)
	cue:Wait(240 - AWAY)
end

------------------------------------------------------------------------------------------------
-- Pick a card. It is the knight. It is always the knight, and it isn't a card
------------------------------------------------------------------------------------------------

local OPENS, FANNED, DRAWS, SHOWS, STANDS, ENDS = 14, 26, 78, 90, 126, 188
local CARDS = 5

local function card(cue: Cue): BasePart
	local part =
		Build.part("Block", Vector3.new(0.56, 0.84, 0.04), Pool.Away, Look.Paper, { Anchored = true, Shadow = false })
	part.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(part)
	return part
end

local function pickACard(cue: Cue)
	local fan, backs = {}, {}
	for i = 1, CARDS do
		fan[i], backs[i] = card(cue), card(cue)
		backs[i].Size, backs[i].Color = Vector3.new(0.4, 0.68, 0.05), if i % 2 == 0 then Look.Fir else Look.Ember
	end
	local knight = Look.put(Look.piece("Knight", 1.5), cue.Maid)
	cue.Maid:Add(Hands.draw(cue.Body, 210, function(frame)
		local facing = way(cue)
		local left, right = Hands.at(cue.Body, "Left"), Hands.at(cue.Body, "Right")
		local open = math.clamp((frame - OPENS) / (FANNED - OPENS), 0, 1)
		for i, one in fan do
			local isDrawn = i == 3 and frame >= DRAWS
			local at
			if frame < OPENS or frame > ENDS or (isDrawn and frame >= STANDS) then
				at = Pool.Away
			elseif isDrawn then
				local up = math.clamp((frame - DRAWS) / (SHOWS - DRAWS), 0, 1)
				-- He turns it round: this side is for you.
				at = (facing + right) * CFrame.new(0, 0.5, -0.1) * CFrame.Angles(0, math.pi * up, 0)
			else
				local turn = (i - 3) * 0.32 * open
				at = (facing + left) * CFrame.Angles(0, 0, -turn) * CFrame.new(0, 0.55, -0.12 - i * 0.03)
			end
			one.CFrame = at
			backs[i].CFrame = if at == Pool.Away then at else at * CFrame.new(0, 0, -0.01)
		end
		if frame >= STANDS and frame < ENDS then
			local jump = math.exp(-(frame - STANDS) * 0.2)
			local bows = CFrame.Angles(0.12 * math.sin(frame * 0.2) * math.clamp((frame - 145) / 10, 0, 1), 0, 0)
			knight:PivotTo((facing + right) * CFrame.new(0, 0.18 + 0.4 * jump, 0) * bows)
		else
			knight:PivotTo(Pool.Away)
		end
	end))
	cue:Wait(FANNED)
	Look.sound("SceneCloth", cue.Body.Root, { Volume = 0.35, Pitch = 1.7 })
	cue:Wait(STANDS - FANNED)
	Look.sound("Voila", cue.Body.Root, { Volume = 0.6 })
	Look.puff(Hands.at(cue.Body, "Right") + Vector3.new(0, 0.7, 0), 1.8, 0.35)
	cue:Wait(ENDS - STANDS)
	Look.puff(Hands.at(cue.Body, "Right") + Vector3.new(0, 0.7, 0), 1.6, 0.35)
	Look.sound("Gone", cue.Body.Root, { Volume = 0.5 })
	cue:Wait(210 - ENDS)
end

------------------------------------------------------------------------------------------------
-- Gone. The cape falls in on itself, lies there, gets up, and he is in it
------------------------------------------------------------------------------------------------

local COVERED, FLAT, STIRS, BACK = 26, 36, 116, 138

local function gone(cue: Cue)
	local cape = Props.emptyCape(cue.Body.Model:GetAttribute("Awake") == true)
	cape.Model.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(cape.Model)
	local hidden: { Keep: () -> (), Give: () -> () }? = nil
	local function show()
		if hidden then
			hidden.Give()
			hidden = nil
		end
	end
	cue.Maid:Add(function()
		show()
		Look.opens(cue.Body, 0)
	end)
	cue.Maid:Add(Hands.draw(cue.Body, 200, function(frame)
		local feet = way(cue) + Hands.feet(cue.Body)
		if frame < COVERED or frame >= BACK then
			cape.Place(Pool.Away, 0, 0, 0)
			show()
			Look.opens(
				cue.Body,
				if frame < 14 then frame / 14 elseif frame < BACK then 1 else 1 - math.clamp((frame - 170) / 26, 0, 1)
			)
			return
		end
		hidden = hidden or Look.hide(cue.Body)
		if hidden then
			hidden.Keep()
		end
		local fall = math.clamp((frame - COVERED) / (FLAT - COVERED), 0, 1) ^ 2
		if frame > STIRS then
			fall = 1 - math.clamp((frame - STIRS) / (BACK - STIRS), 0, 1) ^ 0.6
		end
		-- Nobody is in it. Something moves all the same, once.
		local stirs = if frame > 76 and frame < 88 then 0.1 * math.sin((frame - 76) / 12 * math.pi) else 0
		cape.Place(feet, fall - stirs, 0.3 * (1 - fall), frame / 60)
	end))
	cue:Wait(COVERED)
	Look.sound("SceneCloth", cue.Body.Root)
	cue:Wait(FLAT - COVERED)
	Look.sound("Gone", cue.Body.Root)
	Fx.dust(Hands.feet(cue.Body), 3)
	cue:Wait(BACK - FLAT)
	Look.sound("Voila", cue.Body.Root)
	Look.puff(cue.Body.Root.Position, 4)
	cue:Wait(200 - BACK)
end

------------------------------------------------------------------------------------------------
-- Won, and lost
------------------------------------------------------------------------------------------------

local THROWN, STILL_UP = 92, 144
local function doesntComeDown(cue: Cue)
	local pawn = Look.put(Look.piece("Pawn", 0.8), cue.Maid)
	local left: Vector3? = nil
	cue.Maid:Add(Hands.draw(cue.Body, STILL_UP, function(frame)
		if frame < 60 then
			return
		elseif frame < THROWN then
			left = Hands.at(cue.Body, "Right")
		end
		local since = math.max(0, frame - THROWN) / 60
		local from = left or Hands.at(cue.Body, "Right")
		pawn:PivotTo(CFrame.new(from + Vector3.new(0, 0.2 + 26 * since, 0)) * CFrame.Angles(since * 7, 0, since * 5))
	end))
	cue:Wait(16)
	Look.sound("SceneCloth", cue.Body.Root, { Volume = 0.6 })
	cue:Wait(THROWN - 16)
	Look.sound("SceneSwing", cue.Body.Root, { Volume = 0.5, Pitch = 1.4 })
	cue:Wait(STILL_UP - THROWN)
	pawn:PivotTo(Pool.Away)
	Look.sound("ScenePiece", cue.Body.Root)
	cue:Wait(210 - STILL_UP)
end

local GIVEN = 78
local function hadItForAYear(cue: Cue)
	local crown = Look.put(Props.crown(), cue.Maid)
	cue.Maid:Add(Hands.draw(cue.Body, GIVEN, function()
		crown:PivotTo(way(cue) + Hands.between(cue.Body) + Vector3.new(0, 0.32, 0))
	end))
	cue:Wait(GIVEN)
	Look.sound("ScenePiece", cue.Body.Root)
	Look.puff(Hands.between(cue.Body) + Vector3.new(0, 0.4, 0), 1.8, 0.4, Look.Brass)
	crown:PivotTo(Pool.Away)
	cue:Wait(195 - GIVEN)
end

return {
	BiggerGlasses = { Pose = "BiggerGlasses", Effect = biggerGlasses },
	PickACard = { Pose = "PickACard", Effect = pickACard },
	ThinksOfHippo = { Pose = "ThinksOfHippo", Loop = true, Effect = Bubble.hippo },
	Gone = { Pose = "Gone", Effect = gone },
	Win = { Pose = "Win", Effect = doesntComeDown },
	Lose = { Pose = "Defeat", Effect = hadItForAYear },
}
