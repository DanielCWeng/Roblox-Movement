--!strict
--[[
	Emotes: who is doing which one, as the attribute Emote on the body: "<id>/<serial>/<place>/<room>". The serial makes the
	same emote twice two different values. Place 1 began it, 2 and up have joined; so many more have room.
	Owner: MODES. Drawn by client/Modes/EmoteSystem.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")

type Fighter = FightTypes.Fighter
export type Showing = { Id: string, At: Vector3, Place: number, Joined: number, StaysUntil: number }

local RULES = Config.Game.Emotes

local ARRIVE_SECONDS = 0.7 -- whoever joins, or bows before a duel, has just been put there; until their own machine knows, they seem to be elsewhere

local Emotes = {}

local showing: { [Fighter]: Showing } = setmetatable({}, { __mode = "k" }) :: any
local serial = 0

function Emotes.of(fighter: Fighter): Showing?
	return showing[fighter]
end

-- How many more could join this one.
function Emotes.room(fighter: Fighter): number
	local own = showing[fighter]
	if not own or own.Place ~= 1 then
		return 0
	end
	local rule = RULES.Joinable[own.Id]
	return if rule then rule.Others - own.Joined else 0
end

local function tell(fighter: Fighter)
	local own = showing[fighter] :: Showing
	serial += 1
	fighter.Model:SetAttribute("Emote", `{own.Id}/{serial}/{own.Place}/{Emotes.room(fighter)}`)
end

local function put(fighter: Fighter, id: string, place: number, hasArrived: boolean)
	showing[fighter] = {
		Id = id,
		At = fighter.Root.Position,
		Place = place,
		Joined = 0,
		StaysUntil = if hasArrived then os.clock() + ARRIVE_SECONDS else 0,
	}
	tell(fighter)
end

-- "Win" is the character's own win pose. hasArrived: the server has put them there just now.
function Emotes.show(fighter: Fighter, id: string, hasArrived: boolean?)
	put(fighter, id, 1, hasArrived == true)
end

function Emotes.stop(fighter: Fighter)
	if showing[fighter] then
		showing[fighter] = nil
		fighter.Model:SetAttribute("Emote", nil)
	end
end

-- Puts somebody next to whoever began, facing them or, for a row of bows, looking the same way.
function Emotes.join(joiner: Fighter, first: Fighter)
	local own = showing[first] :: Showing
	own.Joined += 1
	local feet = Fighters.feet(first)
	local rule = RULES.Joinable[own.Id]
	local at: CFrame
	if rule.Others == 1 then
		at = feet * CFrame.new(0, 0, -rule.Apart) * CFrame.Angles(0, math.pi, 0)
	else
		local side = if own.Joined % 2 == 1 then 1 else -1
		at = feet * CFrame.new(side * math.ceil(own.Joined / 2) * rule.Apart, 0, 0)
	end
	Fighters.place(joiner, at)
	put(joiner, own.Id, own.Joined + 1, true)
	-- The first one starts again, so that both do it together.
	tell(first)
end

-- Whoever has walked away isn't doing it any more. Called a few times a second by EmoteSystem.
function Emotes.look()
	for fighter, own in table.clone(showing) do
		if Fighters.get(fighter.Id) ~= fighter then
			showing[fighter] = nil
		elseif os.clock() < own.StaysUntil then
			continue
		elseif (fighter.Root.Position - own.At).Magnitude > RULES.MoveStuds and not fighter.Safe then
			Emotes.stop(fighter)
		end
	end
end

return Emotes
