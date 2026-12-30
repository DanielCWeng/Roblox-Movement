--!strict
--[[
	Grades: which badge a blow earns when the move's own data doesn't name one. Owner: CORE_KIT.
	Book: the first hit between two people who had left each other alone. Best: all four punches landed on one person.
	Excellent: one skill hit two people. Good: a skill blocked. Mistake: parried or countered. Miss: a skill up close that
	touched nobody. Blows and Casts ask; Fx.badge shows.
]]

local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../Fx/Fx")
local Punches = require("@game/ReplicatedStorage/Shared/Core/Punches")

type Body = ClientTypes.Body

local QUIET = Config.Art.BadgeShow.FightOverAfterSeconds
local LAST = #Config.Feel.M1.Hits
local KEEP = 5 -- seconds a cast is remembered
local CLOSE = { Strike = true, EnPassant = true } -- kinds of skill that are over when they end; shots still fly

type Seen = { At: number, Victims: { [number]: boolean }, Count: number }

local Grades = {}

local fights: { [string]: number } = {} -- two fighters -> when they last touched
local strings: { [string]: number } = {} -- attacker and victim -> punches landed in a row
local casts: { [number]: Seen } = {}

local function touched(cast: number?, victim: number): Seen?
	if not cast then
		return nil
	end
	local now = os.clock()
	local seen = casts[cast]
	if not seen then
		for id, old in casts do
			if now - old.At > KEEP then
				casts[id] = nil
			end
		end
		seen = { At = now, Victims = {}, Count = 0 }
		casts[cast] = seen
	end
	if not seen.Victims[victim] then
		seen.Victims[victim] = true
		seen.Count += 1
	end
	return seen
end

local function isOpening(a: number, b: number): boolean
	local now = os.clock()
	local pair = `{math.min(a, b)}/{math.max(a, b)}`
	local last = fights[pair]
	fights[pair] = now
	return last == nil or now - last > QUIET
end

local function wholeString(message: any): boolean
	local key = `{message.Attacker}/{message.Victim}`
	local index = tonumber(string.match(Punches.plain(message.Move), "^M1_(%d)$"))
	local before = strings[key] or 0
	local isNext = index == 1 or index == before + 1
	strings[key] = if isNext then index :: any else nil
	return index == LAST and before == LAST - 1
end

function Grades.blow(message: any, attacker: Body?, victim: Body)
	if message.Outcome == "Dodged" then
		return
	end
	local seen = touched(message.Cast, message.Victim)
	local opening = isOpening(message.Attacker, message.Victim)
	local isPunch = string.sub(message.Move, 1, 2) == "M1" or string.sub(message.Move, 1, 4) == "Dash"
	if message.Outcome == "Blocked" then
		if not isPunch then
			Fx.badge(victim, "Good")
		end
		return
	elseif not attacker then
		return
	elseif message.Outcome == "Parried" or message.Outcome == "Countered" then
		Fx.badge(attacker, "Mistake")
		return
	end
	local best = message.Outcome == "Hit" and wholeString(message)
	local id = message.Badge
		or (best and "Best")
		or (message.Outcome == "Hit" and not isPunch and seen and seen.Count == 2 and "Excellent")
		or (message.Outcome == "Hit" and opening and "Book")
	if id then
		Fx.badge(attacker, id)
	end
end

-- A cast is over. Only one that ran its whole course can have missed.
function Grades.over(body: Body, cast: number, move: any, reason: string)
	if reason == "Done" and move and CLOSE[move.Kind] and move.Hit and not casts[cast] then
		Fx.badge(body, "Miss")
	end
end

function Grades.rename(from: number, to: number)
	casts[to], casts[from] = casts[from] or casts[to], nil
end

return Grades
