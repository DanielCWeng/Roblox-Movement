--!strict
--[[
	Every Card: all of them at once. How much of it she has in her hands says how hard it is going to be, so whoever stands before her
	can count: a thin fan, or a wheel of cards taller than she is.
]]

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Props = require("../Props")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local FEWEST, MORE = 5, 12 -- cards in the wheel at no and at full share
local FULL = 0.55 -- of the share: from here on it gets the brass and the low note

local function charge(cue: Cue)
	local body, move = cue.Body, cue.Move
	local share = math.clamp(cue.Data.Share or 0, 0, 1)
	local startup = if move then move.Startup else 24
	local count = math.floor(FEWEST + MORE * share + 0.5)
	local tall = 1.5 + 1.5 * share
	local color = if share >= FULL then Look.Brass else Look.Teal
	local cards: { Model } = {}
	for i = 1, count do
		cards[i] = Look.put(Props.slip(tall, if i % 2 == 0 then color else Look.Ink), cue.Maid)
	end
	Look.sound(if share >= FULL then "DeckFull" else "DeckThin", body.Root)
	cue.Maid:Add(Hands.draw(body, startup + 6, function(frame)
		local open = Look.out(frame / 14)
		local swing = Look.smooth((frame - startup + 5) / 6)
		local hub = CFrame.new(Hands.between(body)) * body.Root.CFrame.Rotation
		for i, card in cards do
			local angle = (i - (count + 1) / 2) / count * math.pi * 2 * (0.35 + 0.65 * share) * open
			card:PivotTo(
				hub
					* CFrame.Angles(-swing * 1.5, 0, 0)
					* CFrame.Angles(0, 0, angle + frame * 0.02)
					* CFrame.new(0, (0.7 + 0.7 * share) * open + swing * 1.6, i * 0.03)
			)
		end
	end, function()
		for _, card in cards do
			card:Destroy()
		end
	end))
	cue:Wait(startup)
	-- And all of them go.
	local front = body.Root.CFrame * CFrame.new(0, 0, -3)
	Look.sound("DeckGoes", body.Root)
	Fx.streaks(front, 8 + math.floor(share * 8), 5 + share * 4, color)
	Fx.star(front.Position, 4 + share * 4, Look.Paper)
	for i = 1, count do
		local card = Look.put(Props.slip(tall * 0.8, if i % 2 == 0 then color else Look.Ink))
		local aside, up = math.rad(((i * 7) % count / count - 0.5) * 62), math.rad(((i * 5) % count / count - 0.4) * 34)
		local way = front * CFrame.Angles(up, aside, 0)
		Timeline.add(0.3, function(t)
			card:PivotTo(way * CFrame.new(0, 0, -11 * Look.out(t)) * CFrame.Angles(1.4, t * 9 + i, 0))
		end, function()
			local at = way * CFrame.new(0, 0, -11)
			card:Destroy()
			Paper.throw({
				Size = Vector3.new(0.5, 0.05, 0.74),
				At = at.Position,
				Velocity = at.LookVector * 12 + Vector3.new(0, 7, 0),
				Color = if i % 2 == 0 then color else Look.Paper,
			})
		end)
	end
end

local function lands(cue: Cue)
	if cue.Victim then
		local at = cue.Victim.Root.Position
		Look.ring(at - Vector3.new(0, 1.5, 0), 1, 6, 0.3, { High = 3, Count = 22, Color = Look.Teal })
		Fx.squares(CFrame.new(at), 12, 20, Look.Paper)
	end
end

return { EveryCardCharge = charge, EveryCardHit = lands }
