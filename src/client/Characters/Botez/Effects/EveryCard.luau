--!strict
--[[
	Every Card: all of them at once. First a fan of cards in each hand, then every one of them in somebody's face.
	The middle between the fans stays open: that is where the other one stands.
]]

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Hands = require("../../../Moves/Hands")
local Look = require("../Look")
local Paper = require("../../../Fx/Paper")
local Props = require("../Props")
local Timeline = require("../../../Fx/Timeline")

type Cue = ClientTypes.Cue

local CARDS = 14 -- seven in each hand
local TALL = 2 -- studs
local FAN_FROM, FAN_TO = 34, 128 -- degrees from straight up, on either side of her
local FAN_AWAY = 2.3 -- studs from her to the middle of a card

local function charge(cue: Cue)
	local body, move = cue.Body, cue.Move
	local startup = if move then move.Startup else 24
	local cards: { Model } = {}
	for i = 1, CARDS do
		cards[i] = Look.put(Props.slip(TALL, if i % 2 == 0 then Look.Brass else Look.Ink), cue.Maid)
	end
	Look.sound("DeckFull", body.Root)
	cue.Maid:Add(Hands.draw(body, startup + 6, function(frame)
		local open = Look.out(frame / 14)
		local swing = Look.smooth((frame - startup + 5) / 6)
		local hub = CFrame.new(Hands.between(body)) * body.Root.CFrame.Rotation
		for i, card in cards do
			local side = if i % 2 == 0 then 1 else -1
			local place = math.floor((i - 1) / 2) / (CARDS / 2 - 1)
			local angle = math.rad(FAN_FROM + (FAN_TO - FAN_FROM) * place * open) * -side
			card:PivotTo(
				hub
					* CFrame.Angles(-swing * 1.5, 0, 0)
					* CFrame.Angles(0, 0, angle)
					* CFrame.new(0, FAN_AWAY * open, i * 0.03)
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
	Fx.streaks(front, 14, 8, Look.Brass)
	Fx.star(front.Position, 4, Look.Paper)
	for i = 1, CARDS do
		local card = Look.put(Props.slip(TALL, if i % 2 == 0 then Look.Brass else Look.Ink))
		local aside, up = math.rad(((i * 5) % CARDS / CARDS - 0.5) * 62), math.rad(((i * 3) % CARDS / CARDS - 0.4) * 34)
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
				Color = if i % 2 == 0 then Look.Brass else Look.Paper,
			})
		end)
	end
end

local function lands(cue: Cue)
	if cue.Victim then
		local at = cue.Victim.Root.Position
		Look.ring(at - Vector3.new(0, 1.5, 0), 1, 6, 0.3, { High = 1.2, Count = 22, Color = Look.Teal })
		Fx.squares(CFrame.new(at), 12, 20, Look.Paper)
	end
end

return { EveryCard = charge, EveryCardHit = lands }
