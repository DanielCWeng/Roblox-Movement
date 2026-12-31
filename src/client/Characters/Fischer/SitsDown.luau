--!strict
--[[
	SitsDown: his signature emote. A white wall with a blackboard opens behind him, he slides down it, and that is that: a sip, a
	look at nothing, and after a while three words. For those who stand near, the picture loses its colours meanwhile.
	The same picture ends a duel he has lost (Lose), and is his other portrait. The room: Blackboard; the poses: Poses/Blackboard.
]]

local Animator = require("../../Anim/Animator")
local Blackboard = require("./Blackboard")
local Case = require("./Case")
local ClientTypes = require("../../ClientTypes")
local Costume = require("./Costume")
local Events = require("../../Events")
local Hands = require("../../Moves/Hands")
local Look = require("./Look")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Screen = require("../../Fx/Screen")
local Sounds = require("../../Sound/Sounds")
local Timeline = require("../../Fx/Timeline")

type Cue = ClientTypes.Cue
type Body = ClientTypes.Body

local ALWAYS = 60 * 60 * 10 -- frames: until somebody ends it
local OPENS, SHUTS = 15, 0.2 -- frames; seconds
local DOWN = 110 -- frames of the pose Blackboard
local LOOP = 660 -- of UnderTheBoard
local SLIDES, LANDS = 30, 66
local SIP_FROM, SIP_TO = 62, 128 -- in the loop: the cup leaves the floor, and is on its way back
local BOOTH_WIDE = 8.6 -- studs of wall where others stand beside him

local GREY_WITHIN, COLOR_FROM = 13, 30 -- studs from the eye to him: all grey, all colours
local GREY: { [string]: number } = { Saturation = -1, Contrast = 0.14, Brightness = 0.02 }
local GREY_STEP = 0.05

type Way = { Seated: boolean?, SaysAt: number?, Wide: number?, Dim: boolean? }

local function sound(name: string, at: Vector3)
	Sounds.play(name, at, { Character = "Fischer" })
end

local function say(body: Body)
	local words = Names.text(body.Character.Lines.Blackboard)
	Sounds.voice(body, words)
	Events.Said:Fire(body, words)
end

-- Returns the function that looks how near the eye is. Softly in, softly out. In the booth he is there to be looked at.
local function losesColor(body: Body, maid: ClientTypes.Maid): () -> ()
	local reason, shown = `Blackboard{body.Id}`, 0
	maid:Add(function()
		Screen.tint(reason, nil, 0.5)
	end)
	return function()
		local away = (workspace.CurrentCamera.CFrame.Position - body.Root.Position).Magnitude
		local share = if body.Id < 0 then 1 else 1 - Look.smooth(Look.share(away, GREY_WITHIN, COLOR_FROM))
		if math.abs(share - shown) > GREY_STEP or (share == 0 and shown ~= 0) then
			local first = shown == 0
			shown = share
			local tint: { [string]: any } = {}
			for name, value in GREY do
				tint[name] = value * share
			end
			Screen.tint(reason, tint, if first then 1.6 else 0.2)
		end
	end
end

local function sitsDown(cue: Cue, way: Way)
	local body, maid = cue.Body, cue.Maid
	Case.empty(body, maid)
	Costume.inShirt(body, true)
	maid:Add(function()
		Costume.inShirt(body, false)
	end)
	local room = Blackboard.new(workspace:FindFirstChild("Effects") :: Instance, way.Wide, way.Dim)
	local floor: CFrame, open: number
	local function place(share: number)
		local now = CFrame.lookAlong(Hands.feet(body), Look.flat(body.Root.CFrame.LookVector))
		if
			share ~= open
			or (now.Position - floor.Position).Magnitude > 0.02
			or now.LookVector:Dot(floor.LookVector) < 0.9999
		then
			floor, open = now, share
			room.Place(floor, open)
		end
	end
	maid:Add(function()
		room.Cup(floor, 0)
		local last = open
		Timeline.add(SHUTS, function(t)
			room.Place(floor, last * (1 - t))
		end, room.Remove)
	end)

	local start = if way.Seated then DOWN else 0
	local sits = false
	local turnsGrey = losesColor(body, maid)
	maid:Add(Hands.draw(body, ALWAYS, function(passed)
		local frame = passed + start
		if frame >= DOWN and not sits then
			sits = true
			Animator.play(body, "UnderTheBoard", "Action", { FadeSeconds = 0.12, Hold = true })
		end
		place(Look.smooth(frame / OPENS))
		turnsGrey()
		local tip = 0
		if sits then
			local at = (frame - DOWN) % LOOP
			tip = Look.smooth(Look.share(at, SIP_FROM, SIP_FROM + 16))
				- Look.smooth(Look.share(at, SIP_TO - 12, SIP_TO))
		end
		local hand = Hands.limb(body, "RightHand").CFrame
		room.Cup(Blackboard.held(hand, floor, 62 * tip), Look.smooth(Look.share(frame, 4, 14)))
	end))
	if not way.Seated then
		sound("BoardOpens", body.Root.Position)
		cue:Wait(SLIDES)
		sound("SlidesDown", body.Root.Position)
		cue:Wait(LANDS - SLIDES)
		sound("SitsDown", Hands.feet(body))
	end
	local saysAt = way.SaysAt
	if saysAt then
		cue:Wait(saysAt - (if way.Seated then 0 else LANDS))
		say(body)
	end
	cue:Wait(ALWAYS)
end

local function perform(way: Way): (cue: Cue) -> ()
	return function(cue)
		local isFigure = cue.Body.Id < 0
		sitsDown(cue, {
			Seated = way.Seated,
			SaysAt = if isFigure then nil else way.SaysAt,
			Wide = if isFigure then BOOTH_WIDE else nil,
			Dim = isFigure,
		})
	end
end

return {
	Blackboard = { Pose = "Blackboard", Loop = true, FacesCamera = true, Effect = perform({ SaysAt = 430 }) },
	Lose = { Pose = "Blackboard", Loop = true, Effect = perform({ SaysAt = 210 }) },
	Portrait = { Pose = "UnderTheBoard", Loop = true, Effect = perform({ Seated = true }) },
} :: ClientTypes.Emotes
