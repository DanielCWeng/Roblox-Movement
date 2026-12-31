--!strict
--[[
	The Bluff: a sign over her left hand says what is coming. A teal tower: block it. A pink horse: step in. If she lies, the
	corner of her mouth gives her away for a moment before it is too late to choose; then the sign turns round and shows
	what it really is.
]]

local Animator = require("../../../Anim/Animator")
local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Pieces = require("../../../Model/Pieces")
local Props = require("../Props")
local Timeline = require("../../../Fx/Timeline")

type Body = ClientTypes.Body
type Cue = ClientTypes.Cue
type Sign = "Tower" | "Horse"

local SIZE = 2.7 -- studs: readable from where a fight looks at her
local TURNS = 6 -- frames
local COLORS = { Tower = Look.Teal, Horse = Look.Pink }
local PIECES = { Tower = "Rook", Horse = "Knight" }

type Shown = { Card: Model, Stop: () -> () }
local signs: { [Body]: Shown } = setmetatable({}, { __mode = "k" }) :: any

local function show(cue: Cue, sign: Sign, frames: number, turned: boolean)
	local body = cue.Body
	local before = signs[body]
	if before then
		before.Stop()
	end
	-- She sees her own sign, too: it is on the back for her alone.
	local card = Look.put(Props.card(sign, SIZE, COLORS[sign], body.IsLocal), cue.Maid)
	local mine: Shown = { Card = card, Stop = function() end }
	mine.Stop = Hands.draw(body, frames, function(frame)
		local hand = Hands.at(body, "Left")
		-- Its face to whoever she faces, always upright.
		local at = CFrame.new(hand + Vector3.new(0, 2 + math.sin(frame * 0.12) * 0.12, 0)) * body.Root.CFrame.Rotation
		local flip = if turned then (1 - Look.out(frame / TURNS)) * 180 else 0
		local grow = if turned then 1 else Look.out(frame / 6)
		card:PivotTo(at * CFrame.Angles(0, math.rad(flip), (1 - grow) * 1.4) * CFrame.new(0, (grow - 1) * 2, 0))
	end, function()
		card:Destroy()
		if signs[body] == mine then
			signs[body] = nil
		end
	end)
	signs[body] = mine
	cue.Maid:Add(mine.Stop)
end

local function sign(cue: Cue)
	local which: Sign = cue.Data.Sign
	show(cue, which, cue.Data.Frames or 40, false)
	Look.sound(if which == "Tower" then "SignTower" else "SignHorse", cue.Body.Root)
	Fx.ring(
		CFrame.new(Hands.at(cue.Body, "Left") + Vector3.new(0, 2, 0)) * cue.Body.Root.CFrame.Rotation,
		4,
		0.2,
		COLORS[which]
	)
end

-- The corner of her mouth, and a glint: there for whoever looks at her and not at the sign.
local function tell(cue: Cue)
	Animator.face(cue.Body, "Smug", (cue.Data.Frames or 12) / 60)
	local head = Hands.limb(cue.Body, "Head")
	Fx.star((head.CFrame * CFrame.new(0.5, 0.2, -0.75)).Position, 1.5, Look.Brass)
	Look.sound("BluffTell", cue.Body.Root)
end

local function plays(cue: Cue)
	local body = cue.Body
	local what: Sign = cue.Data.Plays
	local frames = cue.Data.Frames or 8
	if what ~= cue.Data.Sign then
		show(cue, what, frames + 10, true)
		Look.sound("SignTurns", body.Root)
	end
	Animator.play(body, if what == "Tower" then "PlaysTower" else "PlaysHorse", "Action", { FadeSeconds = 0.05 })
	cue:Wait(math.max(0, frames - 3))
	-- What she plays, as big as it hits: a tower straight ahead, a horse from above.
	local model = Look.put(
		Pieces.piece(
			PIECES[what],
			6.4,
			{ Color = COLORS[what], Trim = Look.Paper, Material = Enum.Material.Neon, Detail = 0.4 }
		)
	)
	local front = CFrame.new(Hands.feet(body)) * body.Root.CFrame.Rotation
	Timeline.add(0.3, function(t)
		local go = Look.out(t * 1.6)
		local away = math.max(0, t - 0.55) / 0.45
		if what == "Tower" then
			model:PivotTo(front * CFrame.new(0, -away * 7, -2 - 4.5 * go))
		else
			model:PivotTo(
				front
					* CFrame.new(0, math.sin(go * math.pi) * 3 - away * 7, -1.5 - 5 * go)
					* CFrame.Angles(-0.7 * go, 0, 0)
			)
		end
	end, function()
		model:Destroy()
	end)
	cue:Wait(3)
	Look.sound(if what == "Tower" then "PlaysTower" else "PlaysHorse", body.Root)
	Fx.streaks(front * CFrame.new(0, 2.8, -4), 6, 4, COLORS[what])
end

local function called(cue: Cue)
	local body = cue.Body
	local shown = signs[body]
	if shown then
		shown.Stop()
	end
	Animator.play(body, "BluffCalled", "Reaction", { Seconds = (cue.Data.Frames or 54) / 60, FadeSeconds = 0.05 })
	Animator.face(body, "Shock", 0.8)
	Fx.squares(CFrame.new(Hands.at(body, "Left") + Vector3.new(0, 1.5, 0)), 12, 16, Look.Paper)
	Fx.star(body.Root.Position + Vector3.new(0, 1, 0), 5, Look.Brass)
	Look.sound("BluffCalled", body.Root)
end

return { BluffSign = sign, BluffTell = tell, BluffPlays = plays, BluffCalled = called }
