--!strict
--[[
	SparringBrain: every decision the sparring dummy makes. The Roblox side (server/Sparring)
	describes the situation each tick in a View, calls `update`, and carries out the Commands it gets back by
	pressing the dummy's buttons through Body/InputIntake, exactly like a player.

	How it fights (Config.Practice.Sparring):
	  - Human reactions: anything the player does (starting an attack, stepping into range, getting up) is only
	    acted on after a reaction delay (the difficulty's ReactionSeconds +/- jitter, never under a floor). It
	    never reacts on the first frame.
	  - Defence by chance: one roll per player attack string: block, side-dash, parry, or take the hit.
	    When selfCanBlock is false, block and parry rolls become "take the hit"; when selfHasGuard is false (in a saddle nobody
	    can block at all), they become a dash.
	  - Ragdoll escape: one roll per knockdown (the difficulty's EscapeChance); if it wins, a
	    reaction later it side-dashes out, but only when the knockdown is escapable and its Clock allows it.
	  - Skills, by the roles in the character's Sparring data: an opener on the way in, a finisher instead of the last
	    punch, a punish into somebody's recovery. Each is one roll of SkillChance, and only what would reach is pressed.
	  - The meter: a moment after it is full it awakens, and opens its domain when somebody is near enough.
	  - Jumps: one roll per approach, over the last studs, and instead of a side dash that isn't ready; often a second one in
	    the air after it.
	  - Spacing: circles at SpacingStuds, walks in, swings the 4-hit string, then backs off.
	  - The easy ones show when it is your turn: after their string they stand there winded instead of backing off at once, for
	    WindedSeconds from when you are on your feet.
	  - Whoever only hammers on the punch button (targetMashed) gets blocked more and more often (MashBlockChance), and the
	    answer is a short, soft string (SoftHits). A skill that lands makes them forget it.
	  - Fair offence: never presses an attack while it can't act (stun, hitstop, ragdoll), never attacks a downed
	    player (ragdoll, get-up, wake-up i-frames), and pauses after each combo so the player gets a turn.
	  - Turns itself off (stopReason) if its player leaves, resets, dies or walks too far away.

	Pure module: no Roblox APIs (tested with Lune). Randomness comes from an injectable `rng() -> [0, 1)`.
]]

local SparringBrain = {}

export type Difficulty = {
	ReactionSeconds: number,
	BlockChance: number,
	DashChance: number,
	ParryChance: number,
	Aggression: number,
	EscapeChance: number?,
	SkillChance: number?,
	WindedSeconds: number?, -- stands open after each string of its own
	MashBlockChance: number?, -- on top of BlockChance, once somebody only hammers
	SoftHits: number?, -- punches of its answer to that
}

-- A skill that is ready now. Reach in studs.
export type Skill = { Button: string, Role: "Opener" | "Punish" | "Finisher", Reach: number }

export type Defence = "Block" | "Dash" | "Parry" | "None"
export type Pending = { choice: Defence, at: number, expires: number }
export type Phase = "Off" | "Neutral" | "Approach" | "Attack" | "Pause"

-- What the Roblox side tells the brain every tick.
export type View = {
	now: number,
	distance: number, -- flat distance to the player
	punchRange: number?, -- from here its first punch lands; nil: AttackRangeStuds
	selfCanAct: boolean, -- not stunned, in hitstop, ragdolled, getting up, cutscene-locked or dead
	selfStunned: boolean, -- stunned / ragdolled / getting up (got hit), as opposed to its own hitstop
	selfBusy: boolean, -- in the middle of a move
	selfBlocking: boolean,
	selfSwingSerial: number, -- +1 every time one of its M1 swings starts
	targetDown: boolean, -- player ragdolled, getting up, or in wake-up i-frames
	targetAttackSerial: number, -- +1 every time the player starts an attack
	targetActiveAt: number?, -- when the player's current attack's active frames start (nil: not attacking)
	sideDashReady: boolean,
	frontDashReady: boolean,
	selfRagdolled: boolean?, -- knocked down
	selfCanEscape: boolean?, -- a ragdoll escape would be accepted right now (escapable knockdown + Clock time)
	selfCanBlock: boolean?, -- false when it had better not (nil = true)
	selfHasGuard: boolean?, -- false for a body that has no block at all (nil = true)
	skills: { Skill }?,
	selfMayChain: boolean?, -- the punch that is still running may already be left for a skill
	targetMashed: number?, -- punches the player has thrown since the last skill of theirs that landed
	targetOpenSeconds: number?, -- the player's attack is over and they can't act again for this long
	selfAirborne: boolean?,
	awakenWithin: number?, -- G would do something now, and is worth it when the player is this near
}

-- What the brain asks the Roblox side to do.
--   { Type = "Walk", Mode = "Range", Range = n }   walk to n studs from the player (in or out)
--   { Type = "Walk", Mode = "Strafe", Side = +-1, Range = n }   circle the player at n studs
--   { Type = "Walk", Mode = "Hold" }               stand still
--   { Type = "M1" }
--   { Type = "Skill", Button = "Skill1" to "Skill4" or "Special" }
--   { Type = "Awaken" }
--   { Type = "Winded", On = boolean }   out of breath, for everybody to see
--   { Type = "Block", Down = boolean }
--   { Type = "Jump" }   from the floor, or a second time in the air: whatever it is now
--   { Type = "Dash", Kind = "Side" | "Front", Side = +-1, Escape = true? }   (Escape: a ragdoll escape)
export type Command = { [string]: any }

export type Brain = {
	cfg: any,
	diff: Difficulty,
	rng: () -> number,
	phase: Phase,
	phaseSince: number,
	engageAt: number,
	pauseUntil: number,
	approachDashRolled: boolean,
	swingsAtStart: number,
	inRangeSince: number?,
	rangeReactAt: number,
	targetWasDown: boolean,
	wakeReactAt: number,
	lastAttackSerial: number,
	lastTargetAttackAt: number,
	lastDelay: number,
	pending: Pending?,
	blocking: boolean,
	blockUntil: number,
	parryReleaseAt: number?,
	strafeSide: number,
	strafeSwitchAt: number,
	lastSwingSerial: number,
	wasDown: boolean,
	escapeAt: number?,
	opener: boolean, -- rolled for this approach
	finisher: boolean, -- rolled for this string
	hits: number, -- punches of this string
	soft: boolean, -- its next string is the answer to somebody who hammers
	winded: boolean,
	skillReactAt: number?, -- when it has noticed that the player is in reach of its opener
	punishedSerial: number, -- the attack it last thought about punishing
	punishAt: number?,
	awakenAt: number?,
	jumpRolled: boolean,
	jumpAgainAt: number?, -- when it means to jump a second time
}

local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

function SparringBrain.new(cfg: any, difficulty: string?, rng: (() -> number)?): Brain
	return {
		cfg = cfg,
		diff = cfg.Difficulties[difficulty or cfg.DefaultDifficulty],
		rng = rng or math.random,
		phase = "Off",
		phaseSince = 0,
		engageAt = 0,
		pauseUntil = 0,
		approachDashRolled = false,
		swingsAtStart = 0,
		inRangeSince = nil,
		rangeReactAt = math.huge,
		targetWasDown = false,
		wakeReactAt = -math.huge,
		lastAttackSerial = 0,
		lastTargetAttackAt = -math.huge,
		lastDelay = 0,
		pending = nil,
		blocking = false,
		blockUntil = 0,
		parryReleaseAt = nil,
		strafeSide = 1,
		strafeSwitchAt = 0,
		lastSwingSerial = 0,
		wasDown = false,
		escapeAt = nil,
		opener = false,
		finisher = false,
		hits = cfg.ComboHits,
		soft = false,
		winded = false,
		skillReactAt = nil,
		punishedSerial = 0,
		punishAt = nil,
		awakenAt = nil,
		jumpRolled = false,
		jumpAgainAt = nil,
	}
end

------------------------------------------------------------------------------------------------
-- Building blocks (exported so they can be tested on their own)
------------------------------------------------------------------------------------------------

-- One reaction delay: ReactionSeconds +/- jitter, never under MinReactionSeconds. `r` is a roll in [0, 1).
function SparringBrain.reactionDelay(cfg: any, diff: Difficulty, r: number): number
	local d = diff.ReactionSeconds * (1 + cfg.ReactionJitter * (2 * r - 1))
	return math.max(cfg.MinReactionSeconds, d)
end

-- The defence for one player attack string. `r` is a roll in [0, 1).
function SparringBrain.chooseDefence(diff: Difficulty, r: number): Defence
	local t = diff.BlockChance
	if r < t then
		return "Block"
	end
	t += diff.DashChance
	if r < t then
		return "Dash"
	end
	t += diff.ParryChance
	if r < t then
		return "Parry"
	end
	return "None"
end

-- Why sparring should stop, or nil to keep going.
--   ctx.partnerInGame       the player is still in the server
--   ctx.sameCharacter       the player still has the character they started sparring with (no reset/respawn)
--   ctx.partnerAlive        that character is alive
--   ctx.distance            flat distance between them
function SparringBrain.stopReason(cfg: any, ctx: { [string]: any }): string?
	if not ctx.partnerInGame then
		return "Left"
	elseif not ctx.sameCharacter then
		return "Reset"
	elseif not ctx.partnerAlive then
		return "Died"
	elseif ctx.distance > cfg.StopDistanceStuds then
		return "TooFar"
	end
	return nil
end

local function delay(b: Brain): number
	local d = SparringBrain.reactionDelay(b.cfg, b.diff, b.rng())
	b.lastDelay = d
	return d
end

-- 0: somebody who fights. 1: somebody who does nothing but punch.
local function mashing(b: Brain, view: View): number
	local string = b.cfg.ComboHits
	return math.clamp(((view.targetMashed or 0) - string) / string, 0, 1)
end

local function neutralWait(b: Brain): number
	local range = b.cfg.NeutralSeconds
	return lerp(range[1], range[2], b.rng()) / math.max(b.diff.Aggression, 0.05)
end

local function setPhase(b: Brain, phase: Phase, now: number)
	b.phase = phase
	b.phaseSince = now
end

-- Of the ready skills with this role that reach so far, any one.
local function skillFor(b: Brain, view: View, role: string): Skill?
	local fitting = {}
	for _, skill in view.skills or {} :: { Skill } do
		if skill.Role == role and view.distance <= skill.Reach then
			table.insert(fitting, skill)
		end
	end
	return fitting[1 + math.floor(b.rng() * #fitting * 0.9999)]
end

local function rollSkill(b: Brain): boolean
	return b.rng() < (b.diff.SkillChance or 0)
end

-- Its string begins: the whole one, or the short answer to somebody who hammers.
local function attack(b: Brain, view: View)
	setPhase(b, "Attack", view.now)
	b.hits = if b.soft then b.diff.SoftHits or b.cfg.ComboHits else b.cfg.ComboHits
	b.finisher = not b.soft and rollSkill(b)
	b.swingsAtStart = view.selfSwingSerial
	b.soft = false
end

-- After its string: your turn.
local function pause(b: Brain, view: View, out: { Command })
	setPhase(b, "Pause", view.now)
	b.pauseUntil = view.now + (b.diff.WindedSeconds or b.cfg.PostComboPauseSeconds)
	if b.diff.WindedSeconds then
		b.winded = true
		table.insert(out, { Type = "Winded", On = true })
	end
end

-- Leaves the floor, and decides at once whether that will be all.
local function jump(b: Brain, out: { Command }, now: number)
	table.insert(out, { Type = "Jump" })
	local after = b.cfg.JumpAgainSeconds
	b.jumpAgainAt = if b.rng() < b.cfg.JumpAgainChance then now + lerp(after[1], after[2], b.rng()) else nil
end

local function jumpAgain(b: Brain, view: View, out: { Command })
	local at = b.jumpAgainAt
	if not at or view.now < at then
		return
	elseif view.selfAirborne and view.selfCanAct and not view.selfBusy and not view.selfBlocking then
		table.insert(out, { Type = "Jump" })
	end
	b.jumpAgainAt = nil
end

local function toNeutral(b: Brain, now: number, wait: number?)
	setPhase(b, "Neutral", now)
	b.engageAt = now + (wait or neutralWait(b))
end

------------------------------------------------------------------------------------------------
-- On / off
------------------------------------------------------------------------------------------------

function SparringBrain.activate(b: Brain, now: number)
	b.pending = nil
	b.blocking = false
	b.parryReleaseAt = nil
	b.inRangeSince = nil
	b.rangeReactAt = math.huge
	b.targetWasDown = false
	b.wakeReactAt = -math.huge
	b.lastTargetAttackAt = -math.huge
	b.wasDown = false
	b.escapeAt = nil
	b.punishAt = nil
	b.awakenAt = nil
	b.jumpAgainAt = nil
	b.strafeSwitchAt = now
	-- It notices it's been switched on like anything else: after a reaction delay, then a short look at you.
	toNeutral(b, now, delay(b) + neutralWait(b) * 0.5)
end

-- Returns the commands that put the dummy back in a neutral state (lets go of block).
function SparringBrain.deactivate(b: Brain): { Command }
	b.phase = "Off"
	b.pending = nil
	b.parryReleaseAt = nil
	b.blocking = false
	b.winded, b.soft = false, false
	return { { Type = "Block", Down = false }, { Type = "Winded", On = false } }
end

function SparringBrain.isActive(b: Brain): boolean
	return b.phase ~= "Off"
end

------------------------------------------------------------------------------------------------
-- The tick
------------------------------------------------------------------------------------------------

function SparringBrain.update(b: Brain, view: View): { Command }
	local out: { Command } = {}
	if b.phase == "Off" then
		return out
	end
	local cfg = b.cfg
	local now = view.now
	local near: number = view.punchRange or cfg.AttackRangeStuds
	jumpAgain(b, view, out)

	-- Knocked down: maybe ragdoll-escape (one roll per knockdown, acted on a reaction later, Clock permitting).
	if view.selfRagdolled then
		if not b.wasDown then
			b.wasDown = true
			b.escapeAt = if b.rng() < (b.diff.EscapeChance or 0) then now + delay(b) else nil
		end
		if b.escapeAt and now >= b.escapeAt and view.selfCanEscape then
			table.insert(out, { Type = "Dash", Kind = "Side", Side = if b.rng() < 0.5 then -1 else 1, Escape = true })
			b.escapeAt = nil
		end
	else
		b.wasDown = false
		b.escapeAt = nil
	end

	-- Perception: everything the player does is acted on only after a reaction delay.
	-- Getting up: the player is open again a reaction after their wake-up protection ends.
	if view.targetDown then
		b.targetWasDown = true
		b.wakeReactAt = math.huge
	elseif b.targetWasDown then
		b.targetWasDown = false
		b.wakeReactAt = now + delay(b)
	end
	local targetOpen = not view.targetDown and now >= b.wakeReactAt

	-- Stepping into range.
	if view.distance <= near then
		if not b.inRangeSince then
			b.inRangeSince = now
			b.rangeReactAt = now + delay(b)
		end
	else
		b.inRangeSince = nil
		b.rangeReactAt = math.huge
	end

	-- A new player attack: one defence roll per string.
	if view.targetAttackSerial ~= b.lastAttackSerial then
		b.lastAttackSerial = view.targetAttackSerial
		local newString = now - b.lastTargetAttackAt > cfg.NewExchangeAfterSeconds
		b.lastTargetAttackAt = now
		if newString then
			local roll = b.rng()
			local choice: Defence = SparringBrain.chooseDefence(b.diff, roll)
			if choice == "None" and roll > 1 - (b.diff.MashBlockChance or 0) * mashing(b, view) then
				choice, b.soft = "Block", true
			end
			if choice == "Block" or choice == "Parry" then
				if view.selfCanBlock == false then
					choice = "None" -- Zugzwang: no guard to put up
				elseif view.selfHasGuard == false then
					choice = "Dash"
				end
			end
			if choice ~= "None" then
				local at: number = now + delay(b)
				local pending: Pending = { choice = choice, at = at, expires = at + cfg.DefenceGiveUpSeconds }
				b.pending = pending
			end
		elseif b.blocking then
			-- Still guarding: each attack it sees (a reaction later) keeps the guard up a little longer.
			b.blockUntil = math.max(b.blockUntil, now + delay(b) + cfg.BlockHoldSeconds)
		end
	end

	-- Carry out a pending defence once its reaction delay has passed.
	local p = b.pending
	if p and now >= p.at then
		if now > p.expires then
			b.pending = nil
		elseif p.choice == "Block" then
			-- Holding block works even mid-stun: the guard goes up the moment it can.
			table.insert(out, { Type = "Block", Down = true })
			b.blocking = true
			b.blockUntil = now + cfg.BlockHoldSeconds
			b.pending = nil
			if b.phase == "Attack" or b.phase == "Approach" then
				toNeutral(b, now)
			end
		elseif p.choice == "Dash" then
			if view.selfCanAct and not view.selfBusy and view.sideDashReady then
				table.insert(out, { Type = "Dash", Kind = "Side", Side = if b.rng() < 0.5 then -1 else 1 })
				b.pending = nil
				toNeutral(b, now)
			elseif view.selfCanAct and not view.selfBusy and not view.selfAirborne then
				jump(b, out, now)
				b.pending = nil
				toNeutral(b, now)
			end
		elseif p.choice == "Parry" then
			local due = view.targetActiveAt
			if
				view.selfCanAct
				and not view.selfBusy
				and not view.selfBlocking
				and due
				and due - now <= cfg.ParryLeadSeconds
				and due >= now - 1 / 60
			then
				table.insert(out, { Type = "Block", Down = true })
				b.parryReleaseAt = now + cfg.ParryReleaseSeconds
				b.pending = nil
			end
		end
	end

	-- Let go of block / parry.
	if b.blocking and now >= b.blockUntil then
		table.insert(out, { Type = "Block", Down = false })
		b.blocking = false
		toNeutral(b, now, if b.soft then 0 else delay(b))
	end
	if b.parryReleaseAt and now >= b.parryReleaseAt then
		table.insert(out, { Type = "Block", Down = false })
		b.parryReleaseAt = nil
		toNeutral(b, now, delay(b))
	end
	local guarding = b.blocking or b.parryReleaseAt ~= nil

	-- Circling direction.
	if now >= b.strafeSwitchAt then
		b.strafeSide = if b.rng() < 0.5 then -1 else 1
		local r = cfg.StrafeSwitchSeconds
		b.strafeSwitchAt = now + lerp(r[1], r[2], b.rng())
	end

	local function keepSpacing()
		local band = cfg.SpacingToleranceStuds
		if math.abs(view.distance - cfg.SpacingStuds) > band then
			table.insert(out, { Type = "Walk", Mode = "Range", Range = cfg.SpacingStuds })
		else
			table.insert(out, { Type = "Walk", Mode = "Strafe", Side = b.strafeSide, Range = cfg.SpacingStuds })
		end
	end

	-- G, once it has had a moment to enjoy the thought.
	if view.awakenWithin then
		b.awakenAt = b.awakenAt or now + delay(b) + lerp(cfg.AwakenSeconds[1], cfg.AwakenSeconds[2], b.rng())
		if
			now >= (b.awakenAt :: number)
			and view.distance <= view.awakenWithin
			and view.selfCanAct
			and not view.selfBusy
			and not guarding
		then
			table.insert(out, { Type = "Awaken" })
			b.awakenAt = now + cfg.AwakenSeconds[2] -- if it didn't work, not again at once
			return out
		end
	else
		b.awakenAt = nil
	end

	-- Somebody has missed and stands there.
	local open = view.targetOpenSeconds or 0
	if open <= 0 then
		b.punishAt = nil
	elseif b.punishedSerial ~= view.targetAttackSerial then
		b.punishedSerial = view.targetAttackSerial
		b.punishAt = if rollSkill(b) then now + delay(b) else nil
	end
	if b.punishAt and now >= b.punishAt and view.selfCanAct and not view.selfBusy and not guarding and targetOpen then
		b.punishAt = nil
		local skill = skillFor(b, view, "Punish")
		if skill then
			table.insert(out, { Type = "Skill", Button = skill.Button })
			attack(b, view)
			b.finisher = false
			return out
		elseif b.phase == "Neutral" then
			b.engageAt = now
		end
	end

	-- Offence.
	if b.phase == "Neutral" then
		keepSpacing()
		if now >= b.engageAt and targetOpen and not guarding then
			setPhase(b, "Approach", now)
			b.approachDashRolled, b.jumpRolled = false, false
			b.opener, b.skillReactAt = not b.soft and rollSkill(b), nil
		end
	elseif b.phase == "Approach" then
		table.insert(out, { Type = "Walk", Mode = "Range", Range = near * 0.8 })
		if not targetOpen or guarding or now - b.phaseSince > cfg.ApproachGiveUpSeconds then
			toNeutral(b, now)
		else
			if view.distance > cfg.FrontDashMinStuds and not b.approachDashRolled then
				b.approachDashRolled = true
				local chance = math.min(1, cfg.FrontDashChance * b.diff.Aggression)
				if b.rng() < chance and view.selfCanAct and not view.selfBusy and view.frontDashReady then
					table.insert(out, { Type = "Dash", Kind = "Front", Side = 0 })
				end
			end
			if not b.jumpRolled and view.distance < cfg.JumpInFromStuds and view.distance > near then
				b.jumpRolled = true
				if b.rng() < cfg.JumpInChance * b.diff.Aggression and view.selfCanAct and not view.selfBusy then
					jump(b, out, now)
				end
			end
			local opener = if b.opener
					and view.selfCanAct
					and not view.selfBusy
				then skillFor(b, view, "Opener")
				else nil
			if opener then
				b.skillReactAt = b.skillReactAt or now + delay(b)
			end
			if opener and now >= (b.skillReactAt :: number) then
				b.opener = false
				table.insert(out, { Type = "Skill", Button = opener.Button })
				attack(b, view)
			elseif b.inRangeSince and now >= b.rangeReactAt then
				attack(b, view)
			end
		end
	elseif b.phase == "Attack" then
		local swings = view.selfSwingSerial - b.swingsAtStart
		if view.distance > near then
			table.insert(out, { Type = "Walk", Mode = "Range", Range = near * 0.8 })
		else
			table.insert(out, { Type = "Walk", Mode = "Hold" })
		end
		local finisher = if b.finisher
				and swings >= b.hits - 1
				and (not view.selfBusy or view.selfMayChain)
			then skillFor(b, view, "Finisher")
			else nil
		if view.selfStunned then
			toNeutral(b, now) -- got hit out of it: back off and reset
		elseif finisher and targetOpen and not guarding then
			b.finisher = false
			b.swingsAtStart -= b.hits -- nothing comes after it
			table.insert(out, { Type = "Skill", Button = finisher.Button })
		elseif not view.selfBusy and swings >= b.hits then
			pause(b, view, out)
		elseif not view.selfBusy and (not targetOpen or view.distance > near + cfg.ChaseSlackStuds) then
			-- Knocked them down, or they got away: stop the string and give them a moment.
			pause(b, view, out)
		elseif view.selfCanAct and not view.selfBusy and not guarding and targetOpen then
			table.insert(out, { Type = "M1" })
		end
	elseif b.phase == "Pause" then
		table.insert(
			out,
			if b.winded
				then { Type = "Walk", Mode = "Hold" }
				else { Type = "Walk", Mode = "Range", Range = cfg.SpacingStuds }
		)
		if b.winded and view.targetDown then
			b.pauseUntil = now + (b.diff.WindedSeconds or 0) -- on the floor nobody can use it
		elseif now >= b.pauseUntil then
			toNeutral(b, now)
		end
	end
	if b.winded and (b.phase ~= "Pause" or view.selfStunned) then
		b.winded = false
		table.insert(out, { Type = "Winded", On = false })
	end
	b.lastSwingSerial = view.selfSwingSerial
	return out
end

return SparringBrain
