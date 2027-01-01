--!strict
--[[
	ClientState: everything about the game around the fight that this player may know.
	The interface reads State, listens to Changed and calls ask. It never talks to the server itself.
	Each field, and each request, is described in docs/v3/GAME.md, section 13. ModesSystem fills it.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")

export type PlayerRow = {
	UserId: number,
	Name: string,
	Character: string,
	Knockouts: number, -- on this server; so are Falls and Streak
	Falls: number,
	Streak: number,
	Rank: string,
	Title: string,
	Rating: number,
	Place: string, -- "Town", "Duel", "Training", "Choosing"
}

export type Duel = {
	Id: number, -- 0 while it is only asked for
	Stage: "Asked" | "Waiting" | "Countdown" | "Fighting" | "BetweenRounds" | "Result",
	Opponent: number, -- UserId; 0: a partner made of clockwork
	OpponentName: string,
	EndsAt: number, -- server time of whatever is counting down
	Score: { number }, -- mine, theirs
	Board: number?, -- 1 to 4
	Round: number?,
	Rated: boolean?,
	SuddenDeath: boolean?,
	Partner: boolean?,
	Result: "Won" | "Lost" | "Drawn" | nil,
	RatingChange: number?,
	RematchAsked: { boolean }?, -- mine, theirs
}

export type State = {
	Phase: "Loading" | "Title" | "Introduction" | "Choosing" | "Playing" | "KnockedOut" | "Watching",
	-- The parts of Config.Game.NewProfile this player may see, with Level, LevelXp, LevelCost and RankName
	Profile: { [string]: any },
	ProfileSafe: boolean, -- false: could not be loaded, nothing will be saved; say so
	Players: { PlayerRow },
	Character: string,
	Rung: number?, -- how strong the partners in town are for me, 1 to #Config.Practice.Sparring.Ladder
	FreeAt: number, -- server time from which one isn't in a fight any more
	-- The last K.O. against me. Moves: the three that hurt most. Tip: one useful sentence, GAME.md, section 5
	Knockout: {
		By: number?, -- user id, if it was a player
		Fighter: number?,
		ByName: string, -- "" if nobody did it
		Left: number?, -- the health they had left
		Move: string,
		Damage: number,
		ReadyAt: number,
		Moves: { { Name: string, Damage: number } },
		Tip: string?,
	}?,
	Duel: Duel?,
	Requests: { { From: number, Name: string, Character: string, Rating: number, EndsAt: number } },
	Muted: { number }, -- user ids whose requests I don't want to hear
	Training: {
		InBay: number?,
		Mine: boolean?, -- I was here first and say what stands there
		Dummy: string?, -- a mode of Config.Practice.Dummy, or "Sparring"
		Difficulty: string?,
		Character: string?, -- whom the partner plays
		Options: { [string]: boolean }?, -- NoCooldowns, FullMeter, EndlessAwakening
		TogetherWith: number?, -- user id of whom I'd like to practise with
		Together: boolean?, -- and they with me
	},
	Tutorial: {
		Character: string, -- whose lesson
		Step: string, -- of Core/LessonPlan, or "Over": the last line stands there
		Index: number,
		Of: number,
		Progress: number,
		Goal: number,
		King: number, -- fighter id
		Why: string?, -- why the last try missed (server/Modes/LessonTry)
		Watch: boolean, -- a double is showing it
		Done: boolean, -- the next one is about to come
		GaveUp: boolean, -- done without having done it
	}?,
	Tasks: { { Id: string, Text: string, Progress: number, Goal: number, Paid: boolean } },
	Boards: { [string]: { { Name: string, Value: number, UserId: number } } }, -- Knockouts, Streak, Rating
	Watching: number?, -- fighter id
	Nearby: { Duel: number?, Join: number? }, -- whom E would ask for a duel (user id), whose emote it would join (fighter id)
	PrivateServer: { Mine: boolean, Options: { [string]: any }, Counts: boolean }?,
	Passes: { [string]: boolean }, -- of Config.Game.Passes, those that exist: bought or not
	Closing: number?, -- server time at which this server stops
}

export type Offer = { Key: string, Id: number, Kind: "Product" | "Pass", Pawns: number? }

local ClientState = {
	Changed = Signal.new() :: Signal.Signal<string>, -- the name of the field
	Toast = Signal.new() :: Signal.Signal<string, { [string]: any }>, -- kind and its data
	Offers = {} :: { Offer }, -- what can be bought with Robux; empty until the owner has made it
}

for key, product in Config.Game.Products :: { [string]: { Id: number?, Pawns: number } } do
	if product.Id then
		table.insert(
			ClientState.Offers,
			{ Key = key, Id = product.Id, Kind = "Product" :: "Product", Pawns = product.Pawns }
		)
	end
end
for key, pass in Config.Game.Passes :: { [string]: { Id: number? } } do
	if pass.Id then
		table.insert(ClientState.Offers, { Key = key, Id = pass.Id, Kind = "Pass" :: "Pass" })
	end
end
table.sort(ClientState.Offers, function(a, b)
	return (a.Pawns or 0) < (b.Pawns or 0)
end)

ClientState.State = {
	Phase = "Loading",
	Profile = {},
	ProfileSafe = true,
	Players = {},
	Character = Config.Game.Spawn.FirstCharacter,
	FreeAt = 0,
	Requests = {},
	Muted = {},
	Training = {},
	Tasks = {},
	Boards = {},
	Nearby = {},
	Passes = {},
} :: State

-- What a field is when the server has nothing to say about it.
local EMPTY: { [string]: any } = { Requests = {}, Muted = {}, Training = {}, Tasks = {}, Boards = {}, Nearby = {} }

-- Only for the modules of client/Modes.
function ClientState.set(field: string, value: any)
	(ClientState.State :: any)[field] = if value == nil then EMPTY[field] else value
	ClientState.Changed:Fire(field)
end

function ClientState.ask(name: string, value: (string | number | boolean)?)
	Net.ask("Ask", {
		Name = name,
		Text = if type(value) == "string" then value else nil,
		Number = if type(value) == "number" then value else nil,
		Flag = if type(value) == "boolean" then value else nil,
	})
end

-- Opens Roblox's own window for one of the Offers.
function ClientState.buy(key: string)
	for _, offer in ClientState.Offers do
		if offer.Key == key then
			if offer.Kind == "Product" then
				MarketplaceService:PromptProductPurchase(Players.LocalPlayer, offer.Id)
			else
				MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, offer.Id)
			end
		end
	end
end

return ClientState
