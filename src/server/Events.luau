--!strict
--[[
	Events: things that happened on the server, for systems that only want to know. Fire them where they happen,
	listen from anywhere. If you need an answer back, call the module instead.
]]

local Signal = require("@game/ReplicatedStorage/Shared/Vendor/Signal")
local FightTypes = require("./Fight/FightTypes")

type Fighter = FightTypes.Fighter

return {
	FighterSpawned = Signal.new() :: Signal.Signal<Fighter>,
	FighterRemoved = Signal.new() :: Signal.Signal<Fighter>,
	MoveStarted = Signal.new() :: Signal.Signal<FightTypes.Cast>,
	-- "M1", "Skill" (Fight/Moves), "Dash", "Block" (Body): somebody did something. Domains and statuses listen.
	Acted = Signal.new() :: Signal.Signal<Fighter, string>,
	HitLanded = Signal.new() :: Signal.Signal<FightTypes.Blow>, -- every outcome, also blocked and dodged
	-- Any health lost, by a blow, a domain, a wall or the tram: victim, how much, a move id or a word for it, whose doing.
	Hurt = Signal.new() :: Signal.Signal<Fighter, number, string, Fighter?>,
	KnockedOut = Signal.new() :: Signal.Signal<Fighter, Fighter?, { Fighter }>, -- victim, who gets it, assists
	AirJumped = Signal.new() :: Signal.Signal<Fighter>, -- the second jump, in the air
	Awakened = Signal.new() :: Signal.Signal<Fighter>,
	-- Counts towards the title of that id (Character.Titles). With a key it counts once per key, e.g. one per card.
	Deed = Signal.new() :: Signal.Signal<Fighter, string, number, string?>,
	DomainOpened = Signal.new() :: Signal.Signal<FightTypes.Domain>,
	DomainClosed = Signal.new() :: Signal.Signal<FightTypes.Domain, string>,
	SceneStarted = Signal.new() :: Signal.Signal<string, { Fighter }>, -- name, who is locked in it
	SceneEnded = Signal.new() :: Signal.Signal<string, { Fighter }>,
	PlaceBroken = Signal.new() :: Signal.Signal<BasePart, Fighter?>,
	SecretFound = Signal.new() :: Signal.Signal<Player, string>,
}
