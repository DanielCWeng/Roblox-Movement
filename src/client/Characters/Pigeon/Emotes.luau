--!strict
-- The Pigeon's emotes: what it holds and what it sits on. The poses are in Poses/Emotes, and the frames have to match.

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Costume = require("./Costume")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local Pieces = require("../../Model/Pieces")
local Pool = require("../../Fx/Pool")

type Cue = ClientTypes.Cue

local LOOP = 240 -- frames of an emote that goes on
local ENDLESS = 1e6

------------------------------------------------------------------------------------------------
-- Steady: four corners in the air, as in the finder of a camera. The head doesn't leave them
------------------------------------------------------------------------------------------------

local HALF, CORNER, LINE = 1.5, 0.55, 0.09 -- studs

local function steadyHead(cue: Cue)
	local head = Hands.limb(cue.Body, "Head")
	local lines: { BasePart } = {}
	for i = 1, 8 do
		lines[i] = Pool.take("Block", Vector3.new(CORNER, LINE, LINE), Pool.Away, {
			Color = Look.Orange,
			Material = Enum.Material.Neon,
		})
	end
	cue.Maid:Add(function()
		for _, line in lines do
			Pool.give(line)
		end
	end)
	cue:Wait(6) -- until it is in the pose
	local at = head.Position
	cue.Maid:Add(Hands.draw(cue.Body, ENDLESS, function(frame)
		local eye = workspace.CurrentCamera.CFrame
		local place = CFrame.new(at) * eye.Rotation
		local half = HALF * (1 + 0.5 * math.max(0, 1 - frame / 8))
		for corner = 0, 3 do
			local x, y = if corner % 2 == 0 then -1 else 1, if corner < 2 then -1 else 1
			local tip = place * CFrame.new(x * half, y * half, 0)
			lines[corner * 2 + 1].CFrame = tip * CFrame.new(-x * CORNER / 2, 0, 0)
			lines[corner * 2 + 2].CFrame = tip * CFrame.new(0, -y * CORNER / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
		end
	end))
	while true do
		Look.sound("CooShort", cue.Body.Root)
		cue:Wait(LOOP)
	end
end

------------------------------------------------------------------------------------------------
-- On the Egg
------------------------------------------------------------------------------------------------

local NEST, STRAWS = 1.5, 16 -- studs, and how many
local HATCHES = 130 -- it looks whether there is news

local function brood(cue: Cue)
	local body = cue.Body
	local king = Look.put(Pieces.piece("King", 1.9, { Color = Look.Paper }), cue.Maid)
	local straws = {}
	for i = 1, STRAWS do
		local round = CFrame.Angles(0, i / STRAWS * math.pi * 2, 0)
		straws[i] = Build.part(
			"Block",
			Vector3.new(1.05, 0.13, 0.13),
			round * CFrame.new(0, 0.1 + (i % 3) * 0.13, -NEST) * Build.turn(0, (i % 5 - 2) * 14, (i % 3 - 1) * 12),
			if i % 3 == 0 then Look.Crust else Look.Crumb
		)
	end
	local nest = Look.put(Build.model("Nest", straws), cue.Maid)
	local at = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector))
	nest:PivotTo(at)
	-- On its side, only the crown looks out in front.
	local lies = at * CFrame.new(0, 0.42, 0.5) * Build.turn(-86, 8, 0)
	cue.Maid:Add(Hands.draw(body, ENDLESS, function(frame)
		-- Something moves. It was the pigeon.
		local now = frame % LOOP
		local shakes = if now > HATCHES and now < HATCHES + 36 then math.sin(now * 0.9) * 0.05 else 0
		king:PivotTo(lies * CFrame.Angles(0, shakes, shakes * 2))
	end))
	while true do
		Look.sound("CooShort", body.Root)
		cue:Wait(HATCHES)
		Look.sound("Egg", body.Root)
		cue:Wait(LOOP - HATCHES)
	end
end

------------------------------------------------------------------------------------------------
-- The Contract
------------------------------------------------------------------------------------------------

local OFF, EATEN = 40, 220 -- frames
local PAGE = Vector3.new(1.05, 1.5, 0.04)

local function paperTrail(cue: Cue)
	local body = cue.Body
	local parts = { Build.part("Block", PAGE, CFrame.identity, Look.Paper) }
	for line = 1, 6 do
		local long = if line == 6 then 0.4 else 0.78 - (line % 3) * 0.1
		local ink = if line == 6 then Look.Orange else Look.Ink
		local at = CFrame.new((long - 0.8) / 2, 0.72 - line * 0.2, 0)
		table.insert(parts, Build.part("Block", Vector3.new(long, 0.06, 0.06), at, ink))
	end
	local page = Look.put(Build.model("Contract", parts), cue.Maid)
	cue.Maid:Add(function()
		Costume.show(body, "Scrap", true)
	end)
	cue:Wait(OFF)
	Costume.show(body, "Scrap", false)
	Look.sound("PageOff", body.Root)
	cue.Maid:Add(Hands.draw(body, EATEN - OFF, function(frame, t)
		local hand = Hands.limb(body, "RightHand")
		local head = Hands.limb(body, "Head").Position
		local at = hand.CFrame * CFrame.new(0, -1.2, 0)
		local opens = math.clamp((frame - 14) / 10, 0, 1)
		-- Turned to its eye, and nobody else's business.
		local facing = CFrame.lookAt(at.Position, head)
		page:PivotTo(if t >= 1 then Pool.Away else at:Lerp(facing, opens))
	end, function()
		page:PivotTo(Pool.Away)
	end))
	for _ = 1, 4 do
		cue:Wait(34)
		Look.sound("Mutters", body.Root)
	end
	cue:Wait(EATEN - OFF - 4 * 34)
	local beak = Hands.limb(body, "Head").CFrame * CFrame.new(0, -0.1, -1)
	Look.sound("Gulp", body.Root)
	Fx.squares(beak, 7, 7, Look.Paper)
	cue:Wait(40)
	-- There is always another one.
	Costume.show(body, "Scrap", true)
	cue:Wait(60)
end

------------------------------------------------------------------------------------------------
-- Speech
------------------------------------------------------------------------------------------------

local WORDS = { 0, 30, 60, 90, 120, 195 }

local function bigCoo(cue: Cue)
	local body = cue.Body
	while true do
		local was = 0
		for i, frame in WORDS do
			cue:Wait(frame - was)
			was = frame
			Look.sound("CooLong", body.Root, { Pitch = 0.9 + (i % 3) * 0.1 })
			local beak = Hands.limb(body, "Head").CFrame * CFrame.new(0, 0, -1.4)
			Fx.ring(beak, 2.6 + i * 0.3, 0.35, if i % 2 == 0 then Look.Green else Look.Purple)
			Look.feathers(CFrame.lookAlong(body.Root.Position, Vector3.yAxis), 1, 6)
		end
		cue:Wait(LOOP - was)
	end
end

return {
	SteadyHead = { Pose = "SteadyHead", Loop = true, Effect = steadyHead },
	Brood = { Pose = "Brood", Loop = true, Effect = brood },
	PaperTrail = { Pose = "PaperTrail", Effect = paperTrail },
	BigCoo = { Pose = "BigCoo", Loop = true, Effect = bigCoo },
}
