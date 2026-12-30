--!strict
--[[
	Clash: two domains opened at once, "Two Boards". Numbers: Config.Fight.Clash.
	Both owners stand in one room. The seam between their halves is the score: every punch that lands moves it. Whoever
	pushes it to the other's wall, or has more ground when the time is over, gets their domain.
]]

local Awakenings = require("./Awakenings")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Domains = require("./Domains")
local EvalBar = require("@game/ReplicatedStorage/Shared/Core/EvalBar")
local Events = require("../Events")
local FightTypes = require("./FightTypes")
local Fighters = require("./Fighters")
local Hits = require("./Hits")
local Interiors = require("./Interiors")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Moves = require("./Moves")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Place = require("../World/Place")
local Scenes = require("./Scenes")
local Tell = require("./Tell")

type Fighter = FightTypes.Fighter

type State = {
	A: Fighter, -- their half is the one behind the owner's mark
	B: Fighter,
	Room: Interiors.Room,
	Shell: CFrame,
	Arena: string, -- where they came from
	Homes: { [Fighter]: CFrame },
	Seam: number, -- studs from the middle; positive: A has more
	Running: boolean,
	EndsAt: number, -- server time
	Scene: Scenes.Scene?, -- the one that opens it
	Over: boolean,
}

local RULES = Config.Fight.Clash
local DOMAIN = Config.Fight.Domain
local FLOOR = Config.Place.DomainSlots.FloorRadius

local Clash = {}

local running: { [Fighter]: State } = {}

local function tell(state: State)
	Net.tell("Scene", nil, {
		Kind = "Clash",
		Slot = state.Room.Slot,
		Fighters = { state.A.Id, state.B.Id },
		Seam = state.Seam,
		EndsAt = state.EndsAt,
		Shell = state.Shell,
	})
end

local function forget(state: State)
	state.Over = true
	state.Running = false
	running[state.A], running[state.B] = nil, nil
end

local function refund(fighter: Fighter)
	local eval = fighter.Eval
	eval.value = math.max(eval.value, Config.Fight.Eval.Max * RULES.LoserRefund)
	Awakenings.release(fighter)
	Awakenings.tell(fighter)
end

-- Both halves fall open: nobody won, or one of them is gone.
local function adjourn(state: State, reason: string)
	if state.Over then
		return
	end
	forget(state)
	Interiors.uncover(state.Room)
	Net.tell("Scene", nil, { Kind = "DomainEnd", Slot = state.Room.Slot, Reason = reason })
	for _, fighter in { state.A, state.B } do
		if Fighters.get(fighter.Id) == fighter then
			Fighters.setSafe(fighter, true)
			refund(fighter)
		end
	end
	task.delay(DOMAIN.CloseSeconds, function()
		for _, fighter in { state.A, state.B } do
			if Fighters.get(fighter.Id) == fighter then
				Fighters.setSafe(fighter, false)
				local home = state.Homes[fighter]
				if not home then
					continue -- it was over before they had left the map
				end
				Fighters.setArena(fighter, state.Arena)
				if not fighter.State.dead then
					Fighters.place(fighter, Place.freeSpot(home))
					Fighters.protect(fighter, DOMAIN.SafeSecondsAfter)
				end
			end
		end
		Interiors.close(state.Room)
	end)
end

local function win(state: State, winner: Fighter, loser: Fighter)
	local feet, other = Fighters.feet(winner), Fighters.feet(loser)
	local apart = Vector3.new(other.X - feet.X, 0, other.Z - feet.Z)
	local origin = if apart.Magnitude > 0.5 then CFrame.lookAt(feet.Position, feet.Position + apart) else feet
	local scene = Scenes.play("Shared", "ClashEnd", { winner, loser }, origin, { Domain = state.Room.Slot })
	if not scene then
		adjourn(state, "Adjourned")
		return
	end
	forget(state)
	refund(loser)
	local domain = Domains.create(winner, { loser }, state.Room, state.Shell, state.Arena)
	for _, fighter in { winner, loser } do
		domain.Homes[fighter] = { At = state.Homes[fighter], Arena = state.Arena }
		Domains.bringIn(domain, fighter)
	end
	scene.Returned = function()
		Domains.goLive(domain)
	end
	domain.Scene = scene
	scene.Ended = function(reason)
		if reason ~= "Done" then
			domain.Domain:Close(reason)
		end
	end
	scene:Mark("Rule")
	Domains.startRules(domain)
end

local function decide(state: State)
	state.Running = false
	if state.Seam > 0 then
		task.spawn(win, state, state.A, state.B)
	elseif state.Seam < 0 then
		task.spawn(win, state, state.B, state.A)
	else
		adjourn(state, "Adjourned")
	end
end

Domains.Meet = function(a: Fighter, b: Fighter, room: Interiors.Room): boolean
	local feet, other = Fighters.feet(a), Fighters.feet(b)
	local middle = feet.Position:Lerp(other.Position, 0.5)
	local toward = Vector3.new(other.X, feet.Y, other.Z)
	local origin = if (toward - feet.Position).Magnitude > 0.5 then CFrame.lookAt(feet.Position, toward) else feet
	local state: State = {
		A = a,
		B = b,
		Room = room,
		Shell = CFrame.new(middle) * origin.Rotation,
		Arena = a.Arena,
		Homes = {},
		Seam = 0,
		Running = false,
		EndsAt = Tell.now() + RULES.Seconds,
		Scene = nil,
		Over = false,
	}
	local scene = Scenes.play("Shared", "ClashOpen", { a, b }, origin, { Domain = room.Slot })
	if not scene then
		return false
	end
	running[a], running[b] = state, state
	EvalBar.domainOpened(a.Eval)
	EvalBar.domainOpened(b.Eval)
	state.EndsAt = scene.EndsAt + RULES.Seconds
	Awakenings.hold(a)
	Awakenings.hold(b)
	Interiors.cover(room, state.Shell, state.Arena, { a, b }, function() end)
	tell(state)
	state.Scene = scene
	scene.Returned = function()
		state.Running = true
		state.EndsAt = Tell.now() + RULES.Seconds
		tell(state)
	end
	scene.Ended = function(reason)
		state.Scene = nil
		if reason ~= "Done" then
			adjourn(state, reason)
		end
	end
	task.spawn(function()
		scene:Mark("Swap")
		for i, fighter in { a, b } do
			state.Homes[fighter] = Fighters.feet(fighter)
			Fighters.setArena(fighter, `Domain{room.Slot}`)
			Fighters.place(fighter, Interiors.mark(room, i))
		end
	end)
	return true
end

function Clash.of(fighter: Fighter): boolean
	return running[fighter] ~= nil
end

-- For whoever has to have them back on the map now: a duel that is decided.
function Clash.breakOff(fighter: Fighter, reason: string)
	local state = running[fighter]
	if state then
		if state.Scene then
			state.Scene:Stop(reason) -- its end adjourns the clash
		end
		adjourn(state, reason)
	end
end

function Clash.step()
	for fighter, state in table.clone(running) :: { [Fighter]: State } do
		if fighter ~= state.A or state.Over then
			continue
		end
		local function isGone(one: Fighter): boolean
			return one.State.dead or Fighters.get(one.Id) ~= one
		end
		if isGone(state.A) or isGone(state.B) then
			Clash.breakOff(fighter, "OwnerFell")
		elseif state.Running and Tell.now() >= state.EndsAt then
			decide(state)
		end
	end
end

-- Fists only, and nobody dies in it.
Moves.Forbidden = function(fighter, moveId)
	return if running[fighter] and MoveClass.of(moveId) ~= "M1" then "FistsOnly" else nil
end

local domainRule = Hits.DomainRule
Hits.DomainRule = function(blow)
	if running[blow.Victim] then
		blow.Damage *= RULES.DamageShare
		blow.Hit.NonLethal = true
	elseif domainRule then
		domainRule(blow)
	end
end

Events.HitLanded:Connect(function(blow)
	local state = running[blow.Attacker]
	if not (state and state.Running and state == running[blow.Victim]) then
		return
	elseif blow.Outcome ~= "Hit" and blow.Outcome ~= "GuardBreak" then
		return
	end
	state.Seam += (FLOOR / RULES.HitsToWin) * (if blow.Attacker == state.A then 1 else -1)
	tell(state)
	if math.abs(state.Seam) >= FLOOR - 1e-6 then
		decide(state)
	end
end)

return Clash
