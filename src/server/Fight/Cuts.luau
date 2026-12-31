--!strict
--[[
	Cuts: signature cuts, the scenes of a second that interrupt a fight at its best moment.
	docs/v3/CUTSCENES.md, section 9. A cut is a scene like any other (Scenes.luau), but nobody is owed one: it plays only if
	everybody in it wants cutscenes, hasn't had one for a while, and no third fighter is close enough to be cheated of a target.

		Strike    the strongest awakened move lands (Move.Cut)
		Answer    a parry
		LastHit   the blow that decides a duel, unless the finisher plays
		Collide   two awakened fighters strike at the same time (a shared scene)
		Entrance, Victory, Defeat   before and after a duel: pictures only, nobody is locked by them.
		          Who has a VictoryOther, too, is seen in that one now and then
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local FightTypes = require("./FightTypes")
local Fighters = require("./Fighters")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Push = require("../Body/Push")
local Rules = require("./Rules")
local Scenes = require("./Scenes")
local Tell = require("./Tell")

type Fighter = FightTypes.Fighter

local RULES = Config.Fight.Cuts

local Cuts = {}

local last: { [any]: { [string]: number } } = setmetatable({}, { __mode = "k" }) :: any
local ANY = "Any"
local random = Random.new()

local function inDuel(fighter: Fighter): boolean
	return string.sub(fighter.Arena, 1, 4) == "Duel"
end

local function wantsIt(fighter: Fighter, name: string, now: number): boolean
	local player = fighter.Player
	if not player then
		return true
	end
	local setting = if Rules.SceneSetting then Rules.SceneSetting(player) else "First time"
	if setting == "Short" or setting == "Off" then
		return false
	end
	local seen = last[player] or {}
	return now - (seen[ANY] or -math.huge) >= RULES.EverySeconds
		and now - (seen[name] or -math.huge) >= RULES.SameEverySeconds
end

-- Nobody but these two anywhere near.
local function alone(a: Fighter, b: Fighter): boolean
	for _, other in Fighters.near(a.Arena, a.Root.Position, RULES.AloneStuds) do
		if other ~= a and other ~= b and not other.State.dead then
			return false
		end
	end
	return true
end

local function remember(cast: { Fighter }, name: string, now: number)
	for _, fighter in cast do
		if fighter.Player then
			local seen: { [string]: number } = last[fighter.Player] or {}
			last[fighter.Player] = seen
			seen[ANY], seen[name] = now, now
		end
	end
end

local function facing(from: Fighter, to: Fighter): CFrame
	local feet, other = Fighters.feet(from), Fighters.feet(to)
	local toward = Vector3.new(other.X, feet.Y, other.Z)
	return if (toward - feet.Position).Magnitude > 0.5 then CFrame.lookAt(feet.Position, toward) else feet
end

local function start(owner: string, name: string, cast: { Fighter }, options: Scenes.Options?): Scenes.Scene?
	local now = Tell.now()
	local how: any = options or {}
	how.Short = false
	local place = if cast[2] then facing(cast[1], cast[2]) else Fighters.feet(cast[1])
	local scene = Scenes.play(owner, name, cast, place, how)
	if scene then
		remember(cast, name, now)
	end
	return scene
end

--[[
	In the middle of a fight. The first one is the hero. Returns nil if it isn't the moment for one; then everything goes on
	as if nobody had asked. What the cut has interrupted has to go on in scene.Returned.
	holds: the hero's move waits for the end of the cut and then goes on.
]]
function Cuts.play(name: string, hero: Fighter, other: Fighter, holds: boolean?): Scenes.Scene?
	local owner = if name == "Collide" then "Shared" else hero.Character.Id
	local exists = if owner == "Shared" then (Config.Fight.Scenes.Shared :: any)[name] else hero.Character.Scenes[name]
	local now = Tell.now()
	if not exists or not (hero.Player or other.Player) or hero.State.dead or other.State.dead then
		return nil
	elseif inDuel(hero) and name ~= "LastHit" then
		return nil -- a duel is only interrupted by its end
	elseif name ~= "LastHit" and not (wantsIt(hero, name, now) and wantsIt(other, name, now)) then
		return nil
	elseif not alone(hero, other) then
		return nil
	end
	return start(owner, name, { hero, other }, { Holds = if holds then hero else nil })
end

-- Neither of the two moves has done anything, so neither is used up.
local function giveBack(fighter: Fighter, moveId: string)
	local key = MoveClass.cooldownKey(fighter.Character, moveId)
	Cooldowns.clear(fighter.Cooldowns, key)
	Tell.vitals(fighter, { Kind = "Cooldown", Move = key, EndsAt = Tell.now(), Seconds = 0 })
end

-- Two awakened fighters hit each other in the same moment. They are thrown apart, and nobody is hurt.
function Cuts.clash(a: Fighter, b: Fighter, blowOfA: string): boolean
	local cast = b.Cast
	if not (cast and a.Model:GetAttribute("Awake") and b.Model:GetAttribute("Awake")) then
		return false
	end
	local move, frame = cast.Move, cast:Frame()
	local strikes = (move.Hit or move.Hits) and move.Startup + move.Active < RULES.ClashMostFrames
	local inTime = frame > move.Startup - RULES.ClashFrames and frame <= move.Startup + move.Active
	local toA = a.Root.Position - b.Root.Position
	local meets = toA.Magnitude < RULES.ClashStuds and b.Aim.Look:Dot(toA.Unit) > 0.5
	if not (strikes and inTime and meets) then
		return false
	end
	local scene = Cuts.play("Collide", a, b)
	if not scene then
		return false
	end
	giveBack(a, blowOfA)
	giveBack(b, cast.MoveId)
	scene.Returned = function()
		local way = facing(a, b).LookVector
		Push.slide(a, -way, RULES.ClashApartStuds, RULES.ClashApartFrames)
		Push.slide(b, way, RULES.ClashApartStuds, RULES.ClashApartFrames)
	end
	return true
end

function Cuts.entranceSeconds(character: string): number
	local timing = Characters.get(character).Scenes.Entrance
	return if timing then timing.Full else 0
end

-- For the modes: before a duel. Both stand still already; whoever wants no cutscenes sees nothing of it.
function Cuts.entrance(hero: Fighter, other: Fighter): Scenes.Scene?
	return if hero.Character.Scenes.Entrance
		then start(hero.Character.Id, "Entrance", { hero, other }, { Show = true })
		else nil
end

-- After it: the winner alone. others: whoever lost has no body any more, but sees it too.
function Cuts.victory(winner: Fighter, others: { Player }?): Scenes.Scene?
	local scenes = winner.Character.Scenes
	if not scenes.Victory or winner.State.dead then
		return nil
	end
	local other = scenes.VictoryOther ~= nil and random:NextNumber() < RULES.OtherVictoryShare
	local name = if other then "VictoryOther" else "Victory"
	return start(winner.Character.Id, name, { winner }, { Show = true, Audience = others })
end

-- And whoever lost, if they have something to say about it. The caller has given them a body to say it with.
function Cuts.defeat(loser: Fighter, others: { Player }?): Scenes.Scene?
	return if loser.Character.Scenes.Defeat and not loser.State.dead
		then start(loser.Character.Id, "Defeat", { loser }, { Show = true, Audience = others })
		else nil
end

-- And whoever lost, if they have something to say about it. The caller has given them a body to say it with.
function Cuts.defeat(loser: Fighter, others: { Player }?): Scenes.Scene?
	return if loser.Character.Scenes.Defeat and not loser.State.dead
		then start(loser.Character.Id, "Defeat", { loser }, { Show = true, Audience = others })
		else nil
end

return Cuts
