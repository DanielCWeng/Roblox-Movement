--!strict
--[[
	Minions: small things with a will: pawns, knights, the Big King. Owner: CORE_KIT.
	Not Humanoids. The server moves points on the floor; clients draw the body named by Look and play its poses.
	They are where their owner is: when the owner goes into a domain, they are gone for everybody who stays outside.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local FightTypes = require("./FightTypes")
local Fighters = require("./Fighters")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Tell = require("./Tell")
local Things = require("./Things")

type Fighter = FightTypes.Fighter

export type Minion = {
	Id: number,
	Owner: Fighter,
	Look: string, -- a function in the character's World or Effects module that builds the body
	At: CFrame,
	Health: number,
	Radius: number,
	Memory: { [string]: any },
	Say: (Minion, cue: string, data: { [string]: any }?) -> (),
	Remove: (Minion, reason: string) -> (),
}

export type Plan = {
	Look: string,
	At: CFrame,
	Health: number,
	Radius: number,
	Height: number?,
	Seconds: number, -- lives this long at most
	Think: (Minion, dt: number) -> (), -- moves it by setting At; may call Hits.deal
	Hurt: ((Minion, by: Fighter, amount: number) -> ())?, -- default: loses health, gone at 0
}

type State = {
	Minion: Minion,
	Plan: Plan,
	Thing: Things.Thing,
	Forget: () -> (),
	Until: number,
	Last: number,
	Told: CFrame,
	Audience: { Player }, -- who has it on their screen
}

local LIMITS = Config.Fight.Minions
local TELL_EVERY = 1 / 15

local Minions = {}

local states: { State } = {} -- oldest first
local lastId, sinceTold = 0, 0

local function indexOf(minion: Minion): number?
	for i, state in states do
		if state.Minion == minion then
			return i
		end
	end
	return nil
end

local function remove(minion: Minion, reason: string)
	local index = indexOf(minion)
	if index then
		local state = states[index]
		state.Forget()
		table.remove(states, index)
		Net.tell("Fight", state.Audience, { Kind = "MinionEnd", Minion = minion.Id, Reason = reason })
	end
end

local function say(minion: Minion, cue: string, data: { [string]: any }?)
	local index = indexOf(minion)
	if index then
		Net.tell("Fight", states[index].Audience, { Kind = "MinionSay", Minion = minion.Id, Cue = cue, Data = data })
	end
end

-- Shows it to whoever has come into sight of its owner since the last time, and takes it away from whoever has lost them.
local function meet(state: State, audience: { Player })
	local minion, new, lost = state.Minion, {}, {}
	for _, player in audience do
		if not table.find(state.Audience, player) then
			table.insert(new, player)
		end
	end
	for _, player in state.Audience do
		if player.Parent and not table.find(audience, player) then
			table.insert(lost, player)
		end
	end
	state.Audience = audience
	if #new > 0 then
		Net.tell("Fight", new, {
			Kind = "Minion",
			Minion = minion.Id,
			Fighter = minion.Owner.Id,
			Look = minion.Look,
			At = minion.At,
			Radius = minion.Radius,
			Height = state.Thing.Height,
		})
	end
	if #lost > 0 then
		Net.tell("Fight", lost, { Kind = "MinionEnd", Minion = minion.Id, Reason = "Left" })
	end
end

function Minions.of(owner: Fighter): { Minion }
	local found = {}
	for _, state in states do
		if state.Minion.Owner == owner then
			table.insert(found, state.Minion)
		end
	end
	return found
end

-- Over the limit (Config.Fight.Minions) the owner's oldest one leaves.
function Minions.add(owner: Fighter, plan: Plan): Minion?
	local own = Minions.of(owner)
	if #own >= LIMITS.PerOwner then
		remove(own[1], "Replaced")
	elseif #states >= LIMITS.PerServer then
		return nil
	end
	lastId += 1
	local minion: Minion = {
		Id = lastId,
		Owner = owner,
		Look = plan.Look,
		At = plan.At,
		Health = plan.Health,
		Radius = plan.Radius,
		Memory = {},
		Say = say,
		Remove = remove,
	}
	local thing: Things.Thing = {
		Arena = owner.Arena,
		At = plan.At,
		Radius = plan.Radius,
		Height = plan.Height or plan.Radius * 2,
		Owner = owner,
		Struck = function(by, damage)
			if plan.Hurt then
				plan.Hurt(minion, by, damage)
				return
			end
			minion.Health -= damage
			say(minion, "Hurt", { Health = minion.Health })
			if minion.Health <= 0 then
				remove(minion, "Beaten")
			end
		end,
	}
	local now = Fighters.time(owner)
	local state: State = {
		Minion = minion,
		Plan = plan,
		Thing = thing,
		Forget = Things.add(thing),
		Until = now + plan.Seconds,
		Last = now,
		Told = plan.At,
		Audience = {},
	}
	table.insert(states, state)
	meet(state, Tell.audience(owner))
	return minion
end

local function tellPlaces()
	local byOwner: { [Fighter]: { Kind: "Minions", Ids: { number }, At: { CFrame } } } = {}
	local audiences: { [Fighter]: { Player } } = {}
	for _, state in states do
		local minion = state.Minion
		local audience = audiences[minion.Owner] or Tell.audience(minion.Owner)
		audiences[minion.Owner] = audience
		meet(state, audience)
		if minion.At ~= state.Told then
			state.Told = minion.At
			local message = byOwner[minion.Owner] or { Kind = "Minions" :: "Minions", Ids = {}, At = {} }
			byOwner[minion.Owner] = message
			table.insert(message.Ids, minion.Id)
			table.insert(message.At, minion.At)
		end
	end
	for owner, message in byOwner do
		Net.tell("Fx", audiences[owner], message)
	end
end

function Minions.step(dt: number)
	for _, state in table.clone(states) do
		local minion = state.Minion
		local time = Fighters.time(minion.Owner)
		local passed = time - state.Last
		state.Last = time
		if time >= state.Until then
			remove(minion, "Time")
		elseif passed > 0 and indexOf(minion) then
			local ok, problem: any = pcall(state.Plan.Think :: any, minion, passed)
			if not ok then
				warn(`[Minions] {minion.Owner.Character.Id}/{minion.Look}: {problem}`)
				remove(minion, "Error")
			end
			state.Thing.At = minion.At
			state.Thing.Arena = minion.Owner.Arena
		end
	end
	sinceTold += dt
	if sinceTold >= TELL_EVERY then
		sinceTold = 0
		tellPlaces()
	end
end

local function leave(owner: Fighter)
	for _, minion in Minions.of(owner) do
		remove(minion, "Owner")
	end
end

Events.KnockedOut:Connect(leave)
Events.FighterRemoved:Connect(leave)

return Minions
