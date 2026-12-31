--!strict
--[[
	The sisters' emotes. Every one of them needs both: the other one steps in for as long as it lasts, and both play the pose of
	the same name, each her own version (Poses/Emotes). Frames here follow their keys.
]]

local Animator = require("../../Anim/Animator")
local ClientTypes = require("../../ClientTypes")
local Company = require("./Company")
local Costume = require("./Costume")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local Props = require("./Props")
local Sister = require("./Sister")

type Body = ClientTypes.Body
type Cue = ClientTypes.Cue

local ENDLESS = 60 * 60 * 10 -- frames of an emote that goes on until somebody ends it
local AT_HER_SIDE = CFrame.new(2.6, 0, 0)

-- The other one comes in: at offset from the feet of the first, for frames.
local function bring(cue: Cue, pose: string, offset: CFrame, frames: number, options: { Mirror: boolean? }?): Body
	local body = cue.Body
	cue.Maid:Add(Company.away(body))
	local sister = Sister.new(body.Model, workspace:FindFirstChild("Effects") :: Instance, cue.Maid)
	local floor = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector)) * offset
	Sister.place(sister, floor)
	Look.column(floor.Position, Look.Of[Sister.styleOf(sister.Model)])
	Look.sound("SmallClap", body.Root)
	Animator.play(
		sister,
		pose,
		"Action",
		{ Hold = true, FadeSeconds = 0, Mirror = if options then options.Mirror else nil }
	)
	cue.Maid:Add(Hands.draw(body, frames, function()
		Sister.place(sister, floor)
	end))
	return sister
end

-- You! No, you! Whatever happened, it was the other one.
local function whoseFault(cue: Cue)
	bring(cue, "Argues", AT_HER_SIDE, ENDLESS, { Mirror = true })
	while true do
		Look.sound("Bicker", cue.Body.Root, { Pitch = 1.1 })
		cue:Wait(36)
		Look.sound("Bicker", cue.Body.Root, { Pitch = 0.86 })
		cue:Wait(36)
	end
end

local TAPS, SWINGS, LIFTS = { 14, 26 }, { 58, 66, 84, 92 }, 128
local function glovesOn(cue: Cue)
	local sister = bring(cue, "GlovesOn", AT_HER_SIDE, 200)
	-- They are Little Sis's, whichever of them it is that one plays.
	local boxer = if Sister.styleOf(cue.Body.Model) == "Younger" then cue.Body else sister
	Costume.gloves(boxer, true)
	cue.Maid:Add(function()
		Costume.gloves(boxer, false)
	end)
	local waited = 0
	local function to(frame: number)
		cue:Wait(frame - waited)
		waited = frame
	end
	for _, at in TAPS do
		to(at)
		Fx.star(Hands.between(boxer), 1.8, Look.Paper)
		Look.sound("Gloves", boxer.Root)
	end
	for i, at in SWINGS do
		to(at)
		Fx.star(Hands.at(boxer, if i % 2 == 1 then "Left" else "Right"), 2, Look.Pink)
		Look.sound("Slip", boxer.Root)
	end
	to(LIFTS)
	Look.sound("Bell", boxer.Root)
	Fx.squares(CFrame.lookAlong(boxer.Root.Position + Vector3.new(0, 3, 0), Vector3.yAxis), 14, 14, Look.Pink)
	to(200)
end

local MISSES, MEETS = { 22, 64 }, 109
local function highFive(cue: Cue)
	bring(cue, "HighFive", CFrame.new(0, 0, -4.4) * CFrame.Angles(0, math.pi, 0), 180)
	local waited = 0
	for _, at in MISSES do
		cue:Wait(at - waited)
		waited = at
		Look.sound("Slip", cue.Body.Root)
	end
	cue:Wait(MEETS - waited)
	local hand = Hands.at(cue.Body, "Right")
	Look.sound("HighFive", cue.Body.Root)
	Fx.star(hand, 5, Look.Paper)
	Fx.ring(CFrame.new(hand) * cue.Body.Root.CFrame.Rotation, 9, 0.24, Look.Pink)
	Fx.ring(CFrame.new(hand) * cue.Body.Root.CFrame.Rotation, 6.5, 0.3, Look.Teal)
	cue:Wait(180 - MEETS)
end

-- She stands right behind them, all nine studs of her, and leans over now and then to see what they are looking for.
local function searchParty(cue: Cue)
	bring(cue, "SearchParty", AT_HER_SIDE, ENDLESS)
	local queen = Look.put(Props.queen(), cue.Maid)
	local floor = CFrame.lookAlong(Hands.feet(cue.Body), Look.flat(cue.Body.Root.CFrame.LookVector))
		* CFrame.new(1.3, 0, 4.2)
	cue.Maid:Add(Hands.draw(cue.Body, ENDLESS, function(frame)
		local comes = Look.out(frame / 20)
		local leans = Look.smooth(math.sin(frame / 240 * math.pi * 2 - 0.8)) * 0.16
		queen:PivotTo(floor * CFrame.new(0, (1 - comes) * -10, 0) * CFrame.Angles(-leans, 0, 0))
	end))
	Look.sound("QueenLands", cue.Body.Root)
	while true do
		cue:Wait(150)
		Look.sound("Cricket", cue.Body.Root)
		cue:Wait(90)
	end
end

local FIRST_CLAIM, SECOND_CLAIM = 12, 52
local function win(cue: Cue)
	bring(cue, "Win", AT_HER_SIDE, ENDLESS, { Mirror = true })
	Look.sound("Win", cue.Body.Root)
	cue:Wait(FIRST_CLAIM)
	Fx.squares(CFrame.lookAlong(cue.Body.Root.Position + Vector3.new(0, 3, 0), Vector3.yAxis), 12, 16, Look.Pink)
	cue:Wait(SECOND_CLAIM - FIRST_CLAIM)
	Fx.squares(CFrame.lookAlong(cue.Body.Root.Position + Vector3.new(0, 3, 0), Vector3.yAxis), 12, 16, Look.Teal)
	cue:Wait(ENDLESS)
end

-- On the floor, back to back, and each arm knows exactly whose fault it was.
local function defeat(cue: Cue)
	bring(cue, "Defeat", AT_HER_SIDE, ENDLESS, { Mirror = true })
	Look.sound("Sad", cue.Body.Root)
	cue:Wait(ENDLESS)
end

return {
	WhoseFault = { Pose = "Argues", Loop = true, Effect = whoseFault },
	GlovesOn = { Pose = "GlovesOn", Effect = glovesOn },
	HighFive = { Pose = "HighFive", Effect = highFive },
	SearchParty = { Pose = "SearchParty", Loop = true, Effect = searchParty },
	Win = { Pose = "Win", Effect = win },
	Defeat = { Pose = "Defeat", Effect = defeat },
}
