--!strict
--[[
	ClientState: everything about the game around the fight that this player may know. Owner: MODES.
	The interface reads State, listens to Changed and calls Ask. It never talks to the server itself.
	Each field, and each request, is described in docs/v3/GAME.md, section 13.
]]

local Net = require("@game/ReplicatedStorage/Shared/Net")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

export type PlayerRow = {
	UserId: number,
	Name: string,
	Character: string,
	Knockouts: number,
	Falls: number,
	Streak: number,
	Rank: string,
	Title: string,
	Rating: number,
	Place: string, -- "Town", "Duel", "Training", "Choosing"
}

export type Duel = {
	Id: number,
	Stage: "Asked" | "Waiting" | "Countdown" | "Fighting" | "BetweenRounds" | "Result",
	Opponent: number, -- UserId
	EndsAt: number, -- server time of whatever is counting down
	Score: { number }, -- mine, theirs
	Result: "Won" | "Lost" | "Drawn" | nil,
	RatingChange: number?,
	RematchAsked: { boolean }?, -- mine, theirs
}

export type State = {
	Phase: "Loading" | "Title" | "Choosing" | "Playing" | "KnockedOut" | "Watching",
	Profile: { [string]: any }, -- the parts of Config.Game.NewProfile this player may see
	ProfileSafe: boolean, -- false: could not be loaded, nothing will be saved; say so
	Players: { PlayerRow },
	Character: string,
	-- The last K.O. against me. Moves: the three that hurt most. Tip: one useful sentence, GAME.md, section 5
	Knockout: {
		By: number?,
		ByName: string,
		Move: string,
		Damage: number,
		ReadyAt: number,
		Moves: { { Name: string, Damage: number } },
		Tip: string?,
	}?,
	Duel: Duel?,
	Requests: { { From: number, Name: string, Rating: number, EndsAt: number } },
	Training: { InBay: number?, Dummy: string?, Difficulty: string? },
	Tutorial: { Step: string, Progress: number, Goal: number }?,
	Tasks: { { Id: string, Text: string, Progress: number, Goal: number, Paid: boolean } },
	Boards: { [string]: { { Name: string, Value: number } } }, -- Knockouts, Streak, Rating
	Watching: number?, -- fighter id
	PrivateServer: { Mine: boolean, Options: { [string]: any } }?,
}

local ClientState = {
	Changed = Signal.new() :: Signal.Signal<string>, -- the name of the field
	Toast = Signal.new() :: Signal.Signal<string, { [string]: any }>, -- kind and its data
}

ClientState.State = {
	Phase = "Loading",
	Profile = {},
	ProfileSafe = true,
	Players = {},
	Character = "Gotham",
	Requests = {},
	Training = {},
	Tasks = {},
	Boards = {},
} :: State

function ClientState.ask(name: string, value: (string | number | boolean)?)
	Net.ask("Ask", {
		Name = name,
		Text = if type(value) == "string" then value else nil,
		Number = if type(value) == "number" then value else nil,
		Flag = if type(value) == "boolean" then value else nil,
	})
end

return ClientState
