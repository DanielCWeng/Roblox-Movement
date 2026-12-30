--!strict
--[[
	Emotes: who is doing which one, as the attribute Emote on the body: "<id>/<count>/<place>", so that the same emote twice
	is two different values. Place 1 began it, 2 and up have joined. Owner: MODES. Drawn by client/Modes/EmoteSystem.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")

type Fighter = FightTypes.Fighter
export type Showing = { Id: string, At: Vector3, Place: number, With: Fighter?, Joined: number, Since: number }

local RULES = Config.Game.Emotes

local ARRIVE_SECONDS = 0.7 -- whoever joins is put in place; until their own machine knows, they seem to be elsewhere

local Emotes = {}

local showing: { [Fighter]: Showing } = setmetatable({}, { __mode = "k" }) :: any
local count = 0

function Emotes.of(fighter: Fighter): Showing?
	return showing[fighter]
end

local function put(fighter: Fighter, id: string, place: number, with: Fighter?)
	count += 1
	showing[fighter] =
		{ Id = id, At = fighter.Root.Position, Place = place, With = with, Joined = 0, Since = os.clock() }
	fighter.Model:SetAttribute("Emote", `{id}/{count}/{place}`)
end

-- "Win" is the character's own win pose.
function Emotes.show(fighter: Fighter, id: string)
	put(fighter, id, 1, nil)
end

function Emotes.stop(fighter: Fighter)
	if showing[fighter] then
		showing[fighter] = nil
		fighter.Model:SetAttribute("Emote", nil)
	end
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
	put(joiner, own.Id, own.Joined + 1, first)
	-- The first one starts again, so that both do it together.
	count += 1
	first.Model:SetAttribute("Emote", `{own.Id}/{count}/1`)
end

-- Whoever has walked away isn't doing it any more. Called a few times a second by EmoteSystem.
function Emotes.look()
	for fighter, own in table.clone(showing) do
		if Fighters.get(fighter.Id) ~= fighter then
			showing[fighter] = nil
		elseif own.With and os.clock() - own.Since < ARRIVE_SECONDS then
			continue
		elseif (fighter.Root.Position - own.At).Magnitude > RULES.MoveStuds and not fighter.Safe then
			Emotes.stop(fighter)
		end
	end
end

return Emotes
