--!strict
--[[
	Sessions: everything about one player's visit that isn't saved. JoinSystem opens and closes them; the
	other modules of server/Modes read and write their fields.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Publish = require("./Publish")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

export type Meter = { Character: string, Eval: number, Keep: { [string]: any } }

export type Session = {
	Player: Player,
	Phase: string, -- as in client/Modes/ClientState
	Ready: boolean, -- the client has drawn its first picture
	First: boolean, -- has never been here before
	OfferedUntil: number, -- os.clock: the lesson is on offer, and clockwork leaves them alone
	Character: string, -- played now, or next
	Knockouts: number, -- on this server
	Falls: number,
	Streak: number,
	Rung: number, -- how strong the partners in town are for them: Modes/Ladder
	ReadyAt: number, -- server time from which "Again" works
	Tips: { [string]: string }, -- the last sentence on the K.O. card, by character
	Muted: { [number]: boolean }, -- user ids that may not ask for a duel
	Meter: Meter?, -- what a K.O. doesn't take away
}

local Sessions = {
	-- In this order and nowhere else: whoever has to settle something with a leaver listens here, not to PlayerRemoving.
	Leaving = Signal.new() :: Signal.Signal<Session>,
	Opened = Signal.new() :: Signal.Signal<Session>,
}

local sessions: { [Player]: Session } = {}

function Sessions.open(player: Player): Session
	local session: Session = {
		Player = player,
		Phase = "Loading",
		Ready = false,
		First = false,
		OfferedUntil = 0,
		Character = Config.Game.Spawn.FirstCharacter,
		Knockouts = 0,
		Falls = 0,
		Streak = 0,
		Rung = 1,
		ReadyAt = 0,
		Tips = {},
		Muted = {},
		Meter = nil,
	}
	sessions[player] = session
	Publish.set(player, "Phase", session.Phase)
	Publish.set(player, "Character", session.Character)
	Sessions.Opened:Fire(session)
	return session
end

function Sessions.close(player: Player)
	local session = sessions[player]
	if session then
		Sessions.Leaving:Fire(session)
		sessions[player] = nil
	end
end

-- nil for somebody who has left; everything that waits has to ask again.
function Sessions.of(player: Player): Session?
	return sessions[player]
end

function Sessions.all(): { [Player]: Session }
	return sessions
end

function Sessions.count(): number
	local count = 0
	for _ in sessions do
		count += 1
	end
	return count
end

function Sessions.setPhase(session: Session, phase: string)
	if session.Phase ~= phase then
		session.Phase = phase
		Publish.set(session.Player, "Phase", phase)
	end
end

function Sessions.setCharacter(session: Session, character: string)
	if session.Character ~= character then
		session.Character = character
		Publish.set(session.Player, "Character", character)
	end
end

return Sessions
