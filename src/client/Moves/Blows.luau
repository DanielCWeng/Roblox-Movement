--!strict
--[[
	Blows: what everybody sees, hears and feels when a move meets somebody.
	The own punch already flashes when it touches somebody on this screen (expected); the server's word then adds the rest.
	Shake and push of the camera belong to View/CameraSystem.
]]

local Animator = require("../Anim/Animator")
local Bodies = require("../Bodies")
local Build = require("../Model/Build")
local ClientTypes = require("../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cues = require("./Cues")
local Casts = require("./Casts")
local Doubles = require("../Scenes/Doubles")
local Events = require("../Events")
local Fx = require("../Fx/Fx")
local Grades = require("./Grades")
local Punches = require("@game/ReplicatedStorage/Shared/Core/Punches")
local Rivals = require("./Rivals")
local Sounds = require("../Sound/Sounds")
local Whose = require("../Fx/Whose")

type Body = ClientTypes.Body

local FPS = 60
local MINT = Build.rgb(Config.Art.Colors.Mint)
local SKY = Build.rgb(Config.Art.Colors.Sky)
local FLAG = Build.rgb(Config.Art.Colors.Flag)
local EXPECTED_FOR = 0.6 -- seconds a flash shown ahead of the server counts
local HARD = 13 -- damage from which a skill without a word about it counts as Heavy

local REACTIONS: { [string]: string } = {
	M1_1 = "HitRight",
	M1_2 = "HitLeft",
	M1_3 = "HitGut",
	DashStrike = "HitBack",
}
local TURN = { "HitLeft", "HitRight", "HitGut", "HitBack" }

local Blows = {}

local shown: { [string]: number } = {} -- cast and victim -> when we flashed ahead
local turn = 0

local function key(cast: number?, victim: number): string
	return `{cast or 0}/{victim}`
end

local function weightOf(message: any): string
	if message.Shake then
		return message.Shake
	end
	return if message.Damage >= HARD then "Heavy" elseif message.Damage >= 6 then "Medium" else "Light"
end

-- The punches of a string climb: you hear how far you are.
local function pitchOf(moveId: string): number
	local punch = tonumber(string.match(moveId, "^M1_(%d)")) or 1
	return 1 + (punch - 1) * Config.Feel.HitFlash.PunchPitch
end

local function mainOf(body: Body?): Color3
	return Build.rgb(if body then body.Character.Colors.Main else Config.Art.Colors.Brass)
end

local function mine(message: any): boolean
	local own = Bodies.mine()
	return own ~= nil and (message.Attacker == own.Id or message.Victim == own.Id)
end

-- For Speakers: when too much sounds at once, the own fight is heard.
local function rankOf(isMine: boolean): string
	return if isMine then "Own" else "Around"
end

local function react(victim: Body, message: any)
	local fromBehind = victim.Root.CFrame.LookVector:Dot(message.Direction) > 0.4
	local plain = Punches.plain(message.Move)
	turn = turn % #TURN + 1
	local pose = if fromBehind then "HitGut" else REACTIONS[plain] or TURN[turn]
	local seconds = math.max(message.Stun, 24) / FPS
	Animator.play(victim, pose, "Reaction", { Seconds = seconds, FadeSeconds = 0.03 })
	Animator.flinch(victim, message.Direction, math.clamp(message.Damage / 10, 0.35, 1.2))
	Animator.face(victim, "Hurt", seconds)
end

local onOutcome: { [string]: (message: any, attacker: Body?, victim: Body, at: CFrame, isMine: boolean) -> () } = {}

local function landed(message: any, attacker: Body?, victim: Body, at: CFrame, isMine: boolean)
	local weight = weightOf(message)
	local ahead = shown[key(message.Cast, message.Victim)]
	react(victim, message)
	if not (ahead and os.clock() - ahead < EXPECTED_FOR) then
		local own = if attacker then attacker.Character.Id else nil
		local name = Punches.plain(message.Move) .. "Hit"
		if own and Sounds.exists(name, own) then
			Sounds.play(name, at.Position, { Character = own, Rank = rankOf(isMine) })
		else
			Sounds.play("Hit" .. weight, at.Position, { Pitch = pitchOf(message.Move), Rank = rankOf(isMine) })
		end
		if isMine then
			Fx.struck(victim)
		end
	end
	Fx.impact(at, weight, mainOf(attacker))
end

onOutcome.Hit = landed

function onOutcome.Armoured(message, _attacker, victim, at, isMine)
	Animator.flinch(victim, message.Direction, 0.4)
	Fx.blocked(CFrame.lookAlong(at.Position, -at.LookVector), Build.rgb(Config.Art.Colors.Maple))
	Sounds.play("Blocked", at.Position, { Pitch = 0.8, Rank = rankOf(isMine) })
end

function onOutcome.Blocked(message, _attacker, victim, at, isMine)
	Animator.play(victim, "BlockHit", "Reaction", { FadeSeconds = 0.02 })
	Animator.flinch(victim, message.Direction, 0.25)
	Fx.blocked(CFrame.lookAlong(at.Position, -at.LookVector))
	Sounds.play("Blocked", at.Position, { Rank = rankOf(isMine) })
end

function onOutcome.Parried(message, attacker, victim, at, isMine)
	Animator.play(victim, "Parry", "Reaction", { FadeSeconds = 0.02 })
	Animator.face(victim, "Smug", 0.8)
	if attacker then
		Animator.play(attacker, "Stagger", "Reaction", {
			Seconds = Config.Feel.Parry.AttackerStunFrames / FPS,
			FadeSeconds = 0.03,
		})
		Animator.face(attacker, "Shock", 0.7)
	end
	Fx.star(at.Position, 6, MINT)
	Fx.ring(at, 9, 0.18, MINT)
	Fx.streaks(CFrame.lookAlong(at.Position, -at.LookVector), 8, 8, MINT)
	Fx.squares(at, 10, 16, MINT)
	Fx.badge(victim, "Great")
	Sounds.play("Parry", at.Position, { Rank = rankOf(isMine) })
	if message.Victim == (Bodies.mine() or victim).Id and isMine then
		Fx.flash(MINT, 0.25, 0.12)
	end
end

function onOutcome.GuardBreak(message, attacker, victim, at, isMine)
	landed(message, attacker, victim, at, isMine)
	Animator.play(victim, "GuardBreak", "Reaction", { Seconds = math.max(message.Stun, 30) / FPS, FadeSeconds = 0.03 })
	Animator.face(victim, "Shock", 0.8)
	Fx.ring(at, 12, 0.22, FLAG)
	Fx.debris(at.Position, 8, 16, SKY)
	Fx.badge(victim, "Blunder")
	Sounds.play("GuardBreak", at.Position, { Rank = rankOf(isMine) })
end

function onOutcome.Countered(_message, attacker, victim, at, isMine)
	if attacker then
		Animator.play(attacker, "Stagger", "Reaction", { FadeSeconds = 0.03 })
		Animator.face(attacker, "Shock", 0.7)
	end
	Fx.ring(at, 10, 0.2, mainOf(victim))
	Fx.star(at.Position, 5)
	Sounds.play("Parry", at.Position, { Pitch = 0.85, Rank = rankOf(isMine) })
end

function onOutcome.Dodged(message, _attacker, victim, _at, isMine)
	if message.Perfect then
		Fx.afterimage(victim, SKY, 0.6)
		Fx.badge(victim, "Brilliant")
		Fx.squares(victim.Root.CFrame, 8, 12, SKY)
		Sounds.play("PerfectDodge", victim.Root, { Rank = rankOf(isMine) })
		if isMine then
			local slow = Config.Feel.PerfectDodge.SlowSeconds
			Fx.tint("PerfectDodge", { Saturation = -0.55, Contrast = 0.12 }, 0.05)
			Fx.speedLines(0.5, slow)
			task.delay(slow, Fx.tint, "PerfectDodge", nil, 0.2)
		end
	end
end

-- The own swing touches somebody on this screen, before the server has said anything.
function Blows.expected(castId: number, moveId: string, victim: Body, at: Vector3)
	local playing = Casts.get(castId)
	local move = playing and playing.Move
	local weight = if move and move.Hit and move.Hit.Shake then move.Hit.Shake else "Light"
	Fx.star(at, if weight == "Tiny" then 1.6 else 2.6)
	Sounds.play("Hit" .. weight, at, { Pitch = pitchOf(moveId), Rank = "Own" })
	Fx.struck(victim)
	shown[key(castId, victim.Id)] = os.clock()
	Animator.flinch(victim, victim.Root.Position - (Bodies.mine() or victim).Root.Position, 0.3)
end

-- A cast that got its real id: the flashes shown under the old one still count.
function Blows.rename(from: number, to: number)
	Grades.rename(from, to)
	local prefix = `{from}/`
	for old, at in table.clone(shown) do
		if string.sub(old, 1, #prefix) == prefix then
			shown[old] = nil
			shown[`{to}/` .. string.sub(old, #prefix + 1)] = at
		elseif os.clock() - at > EXPECTED_FOR then
			shown[old] = nil
		end
	end
end

function Blows.seen(message: any)
	local attacker, victim = Bodies.get(message.Attacker), Bodies.get(message.Victim)
	Rivals.traded(message.Attacker, message.Victim)
	if not victim then
		return
	elseif Doubles.isCovered(victim) then
		Events.HitSeen:Fire(message) -- a scene shows it in its own way
		return
	end
	local direction = if message.Direction.Magnitude > 0.1 then message.Direction.Unit else Vector3.zAxis
	local at = CFrame.lookAlong(message.At, direction)
	local isMine = mine(message)
	local handler = onOutcome[message.Outcome]
	if handler then
		Whose.run(Rivals.isElsewhere(attacker or victim, victim), handler, message, attacker, victim, at, isMine)
	end
	Grades.blow(message, attacker, victim)
	if attacker then
		local playing = Casts.get(message.Cast)
		if message.Outcome == "Hit" or message.Outcome == "GuardBreak" then
			Cues.run({
				Body = attacker,
				Name = message.Move .. "Hit",
				At = at,
				Mine = isMine,
				Victim = victim,
				CastId = message.Cast,
				Move = if playing then playing.Move else nil,
				Data = { Damage = message.Damage, Killed = message.Killed, Stun = message.Stun },
			})
		end
	end
	Events.HitSeen:Fire(message)
end

return Blows
