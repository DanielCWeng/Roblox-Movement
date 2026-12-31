--!strict
--[[
	Partner: somebody to fight when nobody is there. It plays any character with the buttons a player has. What to do is
	decided by Core/SparringBrain; here the brain is told what it could see, and its wishes are carried out. Which skill is for
	what comes from Sparring in the character's data file.
]]

local Awakenings = require("../Fight/Awakenings")
local ChessClock = require("@game/ReplicatedStorage/Shared/Core/ChessClock")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local Domains = require("../Fight/Domains")
local Driver = require("./Driver")
local EvalBar = require("@game/ReplicatedStorage/Shared/Core/EvalBar")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../Fight/Fighters")
local Ground = require("../Body/Ground")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local MoveReach = require("@game/ReplicatedStorage/Shared/Core/MoveReach")
local Moves = require("../Fight/Moves")
local Rules = require("../Fight/Rules")
local SparringBrain = require("@game/ReplicatedStorage/Shared/Core/SparringBrain")
local Stature = require("@game/ReplicatedStorage/Shared/Core/Stature")

type Fighter = FightTypes.Fighter
type Skill = SparringBrain.Skill

export type Partner = {
	Fighter: Fighter,
	Brain: SparringBrain.Brain,
	Target: Fighter?,
	Home: CFrame,
	Swings: number,
	Seen: Vector3, -- where it thinks its opponent is
	AgainFor: number, -- the cast whose second press has been made
	Manner: Manner,
	ProvokedBy: Fighter?, -- hit while it was waiting for its turn
	ProvokedAt: number,
}

export type Manner = {
	Rival: Fighter?, -- the only one it fights; nil: whoever comes near
	DifficultyFor: ((opponent: Fighter) -> string)?,
	Roams: boolean?, -- comes to people instead of waiting for them, and lets another partner finish first
}

local RULES = Config.Practice.Sparring
local ROAMING = RULES.Roaming
local FPS = 60
local AWAKEN_FROM = 60 -- studs: an awakening needs nobody near
local ESCAPE = Config.Feel.Clock

local Partner = {}

local attacks: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any -- how many moves everybody has started

-- Those who roam: whom each has taken on, and until when somebody who has just won is left alone.
local taken: { [Fighter]: Fighter? } = {}
local breathUntil: { [Fighter]: number } = setmetatable({}, { __mode = "k" }) :: any

-- Punches since the last skill that landed, and when the last one was.
local mashed: { [Fighter]: { Punches: number, At: number } } = setmetatable({}, { __mode = "k" }) :: any

Events.MoveStarted:Connect(function(cast)
	local fighter, now = cast.Fighter, os.clock()
	attacks[fighter] = (attacks[fighter] or 0) + 1
	if MoveClass.of(cast.MoveId) == "M1" then
		local before = mashed[fighter]
		local since = if before and now - before.At < RULES.ForgetMashingSeconds then before.Punches else 0
		mashed[fighter] = { Punches = since + 1, At = now }
	end
end)
Events.HitLanded:Connect(function(blow)
	if blow.Outcome == "Hit" and MoveClass.of(blow.MoveId) == "Skill" then
		mashed[blow.Attacker] = nil
	end
end)
Events.KnockedOut:Connect(function(victim, winner)
	if winner and winner.Player and not victim.Player then
		breathUntil[winner] = os.clock() + ROAMING.BreathSeconds
	end
end)

function Partner.new(fighter: Fighter, difficulty: string, home: CFrame, manner: Manner?): Partner
	local partner: Partner = {
		Fighter = fighter,
		Brain = SparringBrain.new(RULES, difficulty),
		Manner = manner or {},
		ProvokedBy = nil,
		ProvokedAt = -math.huge,
		Target = nil,
		Home = home,
		Swings = 0,
		Seen = home.Position,
		AgainFor = 0,
	}
	if partner.Manner.Roams then
		fighter.Model:SetAttribute("Roams", true) -- the signs that lead to partners know them from those in the bays by it
	end
	fighter.Maid:Connect(Events.MoveStarted, function(cast)
		if cast.Fighter == fighter and MoveClass.of(cast.MoveId) == "M1" then
			partner.Swings += 1
		end
	end)
	fighter.Maid:Connect(Events.HitLanded, function(blow)
		if blow.Victim == fighter then
			partner.ProvokedBy, partner.ProvokedAt = blow.Attacker, os.clock()
		end
	end)
	fighter.Maid:Add(function()
		taken[fighter] = nil
	end)
	return partner
end

------------------------------------------------------------------------------------------------
-- What it sees
------------------------------------------------------------------------------------------------

local function mayTarget(partner: Partner, other: Fighter): boolean
	local own = partner.Fighter
	return other ~= own
		and Fighters.get(other.Id) == other
		and not other.State.dead
		and not other.Safe
		and other.Arena == own.Arena
		and (other.Team == nil or other.Team ~= own.Team)
		and (Rules.MayFight == nil or Rules.MayFight(own, other)) -- the lesson: nobody to swing at
end

-- May a partner that roams take this one on now? Two at once would be no fun for anybody new, and neither is no pause at all.
local function isMyTurn(partner: Partner, other: Fighter): boolean
	if (other.Root.Position - partner.Home.Position).Magnitude > ROAMING.LeashStuds then
		return false
	elseif partner.ProvokedBy == other and os.clock() - partner.ProvokedAt < ROAMING.ProvokedSeconds then
		return true
	elseif os.clock() < (breathUntil[other] or 0) then
		return false
	end
	for own, target in taken do
		if target == other and own ~= partner.Fighter then
			return false
		end
	end
	return true
end

local function choose(partner: Partner): Fighter?
	local own, rival, old = partner.Fighter, partner.Manner.Rival, partner.Target
	local roams = partner.Manner.Roams == true
	if rival then
		return if mayTarget(partner, rival) then rival else nil
	elseif old and mayTarget(partner, old) and (not roams or isMyTurn(partner, old)) then
		local most = if roams then ROAMING.SightStuds else RULES.StopDistanceStuds
		if (old.Root.Position - own.Root.Position).Magnitude < most then
			return old
		end
	end
	-- Only people. Two partners would fight each other until the server closes.
	local sight = if roams then ROAMING.SightStuds else RULES.SightStuds
	for _, near in Fighters.near(own.Arena, own.Root.Position, sight) do
		if near.Player and mayTarget(partner, near) and (not roams or isMyTurn(partner, near)) then
			return near
		end
	end
	return nil
end

local function namedRoles(fighter: Fighter, moveId: string): { string }
	local data = fighter.Character.Sparring
	local roles: { string } = {}
	for role, list in
		{ Opener = data.Openers, Punish = data.Punishes, Finisher = data.Finishers } :: { [string]: { string } }
	do
		if table.find(list, moveId) then
			table.insert(roles, role)
		end
	end
	return roles
end

local function roleOf(fighter: Fighter, moveId: string): { string }
	local avoids = fighter.Character.Sparring.Avoids
	if avoids and table.find(avoids, moveId) then
		return {}
	elseif Awakenings.isAwake(fighter) or fighter.Style then
		return { "Opener", "Punish", "Finisher" } -- the data names only the skills everybody starts with, and the special
	end
	return namedRoles(fighter, moveId)
end

local function skillsOf(fighter: Fighter): { Skill }
	local now = Fighters.time(fighter)
	local skills: { Skill } = {}
	local function add(button: string, id: string, roles: { string })
		local told = fighter.Character.Sparring.Reach -- of what runs by itself, the numbers of a move don't show it
		local reach = (told and told[id]) or MoveReach.of(Characters.move(fighter.Character.Id, id))
		if reach > 0 and Cooldowns.isReady(fighter.Cooldowns, MoveClass.cooldownKey(fighter.Character, id), now) then
			for _, role in roles do
				table.insert(skills, { Button = button, Role = role :: any, Reach = reach })
			end
		end
	end
	for i, id in fighter.Slots do
		add(Driver.button(fighter, i), id, roleOf(fighter, id))
	end
	add("Special", fighter.Special, namedRoles(fighter, fighter.Special))
	return skills
end

-- A little inside the reach of the punch it would start with.
local function punchRange(fighter: Fighter): number
	local style = if fighter.Style then `:{fighter.Style}` else ""
	return MoveReach.of(Characters.move(fighter.Character.Id, `M1_1{style}`)) - RULES.PunchInsideStuds
end

local function awakenWithin(fighter: Fighter): number?
	local rules = Config.Fight.Awakening
	local now = Fighters.time(fighter)
	if Awakenings.isAwake(fighter) then
		local mayOpen = fighter.Eval.domainsOpened < rules.DomainsPerAwakening
			and now >= fighter.Eval.domainRetryAt
			and (fighter.Character.Ultimate ~= nil or Domains.refusal(fighter) == nil)
		return if mayOpen then Config.Fight.Domain.CastRadius * 0.7 else nil
	end
	local full = if fighter.Character.Meter == "Score"
		then fighter.Score >= (fighter.Character.Passive.Params.PointsToAwaken or math.huge)
		else EvalBar.isMate(fighter.Eval, Config.Fight.Eval)
	if not full then
		return nil
	end
	return AWAKEN_FROM
end

local function canEscape(fighter: Fighter): boolean
	local state, now = fighter.State, Fighters.time(fighter)
	return FighterState.isRagdolled(state, now)
		and not state.ragdollUnescapable
		and ChessClock.settle(fighter.Clock, ESCAPE, now) >= ESCAPE.EscapeCostSeconds
end

local function view(partner: Partner, target: Fighter): SparringBrain.View
	local own = partner.Fighter
	local now, theirs = Fighters.time(own), Fighters.time(target)
	local cast = target.Cast
	local activeAt, openFor = nil, 0
	if cast then
		local move, frame = cast.Move, cast:Frame()
		activeAt = os.clock() + (move.Startup + 1 - frame) / FPS
		local ends = move.Startup + move.Active
		if frame > ends and next(cast.Landed) == nil then
			openFor = (ends + move.Recovery + MoveClass.missed(cast.MoveId, move) - frame) / FPS
		end
	end
	local isRagdolled = FighterState.isRagdolled(own.State, now)
	return {
		now = os.clock(),
		distance = Driver.flat(target.Root.Position - own.Root.Position).Magnitude,
		punchRange = punchRange(own),
		selfCanAct = Driver.isFree(own),
		selfStunned = isRagdolled or FighterState.isGettingUp(own.State, now) or FighterState.isStunned(own.State, now),
		selfBusy = own.Cast ~= nil,
		selfBlocking = own.Guard.blocking,
		selfHasGuard = not Stature.of(own.Character, own.Style).NoBlock,
		selfSwingSerial = partner.Swings,
		targetDown = FighterState.isRagdolled(target.State, theirs)
			or FighterState.isGettingUp(target.State, theirs)
			or FighterState.isInvulnerable(target.State, theirs),
		targetAttackSerial = attacks[target] or 0,
		targetActiveAt = activeAt,
		sideDashReady = Cooldowns.isReady(own.Cooldowns, "Dash", now),
		frontDashReady = Cooldowns.isReady(own.Cooldowns, "FrontDash", now),
		selfRagdolled = isRagdolled,
		selfCanEscape = canEscape(own),
		skills = skillsOf(own),
		selfMayChain = Moves.mayCancel(own, "Skill"),
		targetMashed = if mashed[target] then mashed[target].Punches else 0,
		targetOpenSeconds = openFor,
		selfAirborne = Ground.isAirborne(own),
		awakenWithin = awakenWithin(own),
	}
end

------------------------------------------------------------------------------------------------
-- What it does
------------------------------------------------------------------------------------------------

local function walk(own: Fighter, target: Fighter, command: SparringBrain.Command)
	local way = Driver.flat(target.Root.Position - own.Root.Position)
	local distance = way.Magnitude
	local ahead = if distance > 0.1 then way.Unit else Driver.flat(own.Root.CFrame.LookVector)
	if command.Mode == "Hold" then
		Driver.walk(own, Vector3.zero)
	elseif command.Mode == "Strafe" then
		-- Round the opponent, and a little in or out to stay on the circle.
		local side = Vector3.new(-ahead.Z, 0, ahead.X) * command.Side
		local wish = side + ahead * math.clamp((distance - command.Range) / 4, -0.6, 0.6)
		Driver.walk(own, wish.Unit)
	else
		local off = distance - command.Range
		Driver.walk(own, if math.abs(off) < 0.8 then Vector3.zero else ahead * math.sign(off))
	end
end

local function carryOut(partner: Partner, target: Fighter, command: SparringBrain.Command)
	local own = partner.Fighter
	local kind = command.Type
	if kind == "Walk" then
		walk(own, target, command)
	elseif kind == "M1" then
		Driver.press(own, "M1")
	elseif kind == "Skill" then
		Driver.press(own, command.Button)
	elseif kind == "Jump" then
		if Ground.isAirborne(own) then
			Driver.jumpAgain(own)
		else
			Driver.jump(own)
		end
	elseif kind == "Winded" then
		own.Model:SetAttribute("Winded", command.On or nil)
	elseif kind == "Awaken" then
		Driver.press(own, "Awaken")
	elseif kind == "Block" then
		Driver.hold(own, "Block", command.Down)
	elseif kind == "Dash" then
		local look = Driver.flat(own.Aim.Look)
		look = if look.Magnitude > 0.01 then look.Unit else Vector3.zAxis
		Driver.dash(own, if command.Kind == "Front" then look else Vector3.new(-look.Z, 0, look.X) * command.Side)
	end
end

-- The second press of a skill that has one, when the first has hit.
local function pressAgain(partner: Partner)
	local cast = partner.Fighter.Cast
	local again = cast and cast.Move.Again
	if not (cast and again) or partner.AgainFor == cast.Id or next(cast.Landed) == nil then
		return
	end
	local frame = cast:Frame()
	if frame < again.From or frame > again.To then
		return
	end
	local key = MoveClass.cooldownKey(partner.Fighter.Character, cast.MoveId)
	for i, id in partner.Fighter.Slots do
		if id == key or id == cast.MoveId then
			partner.AgainFor = cast.Id
			Driver.press(partner.Fighter, Driver.button(partner.Fighter, i))
		end
	end
end

-- Lets go of everything: its opponent is gone, or it is about to be.
function Partner.rest(partner: Partner)
	for _, command in SparringBrain.deactivate(partner.Brain) do
		carryOut(partner, partner.Fighter, command)
	end
	partner.Target = nil
	Driver.walk(partner.Fighter, Vector3.zero)
end

function Partner.step(partner: Partner, dt: number)
	local own = partner.Fighter
	if own.State.dead then
		return
	end
	local target = choose(partner)
	if target ~= partner.Target then
		Partner.rest(partner)
		partner.Target = target
		taken[own] = if partner.Manner.Roams then target else nil
		if target then
			local difficultyFor = partner.Manner.DifficultyFor
			if difficultyFor then
				partner.Brain.diff = RULES.Difficulties[difficultyFor(target)]
			end
			partner.Seen = target.Root.Position
			partner.Brain.lastAttackSerial = attacks[target] or 0
			partner.Brain.punishedSerial = attacks[target] or 0
			SparringBrain.activate(partner.Brain, os.clock())
		end
	end
	if not target then
		if not partner.Manner.Rival then
			Driver.home(own, partner.Home, RULES.HomeToleranceStuds)
		end
		return
	end
	if target.Model:GetAttribute("Hidden") ~= true then -- otherwise it goes on looking where it saw them last
		partner.Seen = partner.Seen:Lerp(target.Root.Position, 1 - math.exp(-dt / RULES.AimLagSeconds))
	end
	Driver.aim(own, partner.Seen, target)
	for _, command in SparringBrain.update(partner.Brain, view(partner, target)) do
		carryOut(partner, target, command)
	end
	pressAgain(partner)
	if not own.Cast and own.Aim.Move.Magnitude < 0.1 then
		Driver.watch(own, target.Root.Position, dt)
	end
end

return Partner
