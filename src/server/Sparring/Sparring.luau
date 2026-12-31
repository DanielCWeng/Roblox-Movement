--!strict
--[[
	Sparring: what Modes may ask of the dummies and partners. Whether this player may ask is
	decided before, in Modes. Everything a dummy or partner does goes through Body/InputIntake, like a player.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Dummies = require("./Dummies")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local PartnerBody = require("./Partner")

type Fighter = FightTypes.Fighter

export type Partner = {
	Character: string,
	Difficulty: string,
	DifficultyFor: ((opponent: Fighter) -> string)?, -- asked anew for everybody it takes on
	Roams: boolean?, -- goes to people by itself, one partner at a time: Config.Practice.Sparring.Roaming
	At: CFrame, -- the feet; it waits here and comes back here
	Name: string?,
	Arena: string?,
	Target: Fighter?,
	StaysDown: boolean?, -- doesn't come back after a K.O.: duels
}

-- Somebody without a player, whichever body they have at the moment.
type Post = {
	Plan: Partner?, -- nil: a dummy
	Mode: string,
	Name: string,
	At: CFrame,
	Fighter: Fighter?,
	Step: ((dt: number) -> ())?,
	Gone: boolean,
}

local RULES = Config.Practice
local SPARRING = "Sparring" -- the word at a bay where a partner stands instead of a dummy

local Sparring = {}

local posts: { Post } = {}
local bays: { [number]: Post } = {}

local function enter(post: Post)
	local plan = post.Plan
	local fighter = Fighters.spawn({
		Character = if plan then plan.Character else "Dummy",
		At = post.At,
		Name = post.Name,
		Arena = plan and plan.Arena,
	})
	post.Fighter = fighter
	if plan then
		local partner = PartnerBody.new(fighter, plan.Difficulty, post.At, {
			Rival = plan.Target,
			DifficultyFor = plan.DifficultyFor,
			Roams = plan.Roams,
		})
		post.Step = function(dt)
			PartnerBody.step(partner, dt)
		end
	else
		local dummy = Dummies.new(fighter, post.Mode, post.At)
		post.Step = function(dt)
			if dummy.Mode ~= post.Mode then
				Dummies.setMode(dummy, post.Mode)
			end
			Dummies.step(dummy, dt)
		end
	end
end

local function put(plan: Partner?, mode: string, name: string, at: CFrame): Post
	local post: Post = { Plan = plan, Mode = mode, Name = name, At = at, Fighter = nil, Step = nil, Gone = false }
	table.insert(posts, post)
	enter(post)
	return post
end

local function remove(post: Post)
	if post.Gone then
		return
	end
	post.Gone = true
	local index = table.find(posts, post)
	if index then
		table.remove(posts, index)
	end
	if post.Fighter then
		Fighters.remove(post.Fighter)
	end
end

local function bayAt(bay: number): CFrame
	local plan = Config.Place.Training.Bays[bay]
	local middle = Config.Place.Districts.Training
	local at = Vector3.new(plan.At[1], middle.Top, plan.At[2])
	return CFrame.lookAt(at, Vector3.new(at.X, at.Y, middle.At[2])) -- everybody looks at the path between the bays
end

-- bay: 1 to 4, Config.Place.Training.Bays. mode: one of Config.Practice.Dummy.Modes.
function Sparring.setDummy(bay: number, mode: string)
	local post = bays[bay]
	if post and not post.Plan then
		post.Mode = mode
		return
	elseif post then
		remove(post)
	end
	bays[bay] = put(nil, mode, "Training Dummy", bayAt(bay))
end

-- A partner takes the place of the dummy in this bay and fights whoever comes in.
function Sparring.setBayPartner(bay: number, character: string, difficulty: string)
	local post = bays[bay]
	if post then
		remove(post)
	end
	local at = bayAt(bay)
	bays[bay] = put({ Character = character, Difficulty = difficulty, At = at }, SPARRING, RULES.PartnerName, at)
end

--[[
	A partner that fights Target, or without one whichever player comes near. After a K.O. it comes back at At as a new
	fighter (Events.FighterSpawned), unless StaysDown is set.
]]
function Sparring.addPartner(partner: Partner): Fighter?
	return put(partner, SPARRING, partner.Name or RULES.PartnerName, partner.At).Fighter
end

function Sparring.removePartner(fighter: Fighter)
	for _, post in table.clone(posts) do
		if post.Fighter == fighter then
			remove(post)
		end
	end
end

-- Called once, by SparringSystem.
function Sparring.open()
	for bay, plan in Config.Place.Training.Bays do
		if plan.Dummy == SPARRING then
			Sparring.setBayPartner(bay, Config.Game.Spawn.FirstCharacter, RULES.Sparring.DefaultDifficulty)
		else
			Sparring.setDummy(bay, plan.Dummy)
		end
	end
	local at = Config.Place.BoardDummy
	put(nil, "Stand", RULES.KingName, CFrame.lookAt(Vector3.new(at[1], 0, at[2]), Vector3.zero))

	Events.KnockedOut:Connect(function(victim)
		for _, post in posts do
			if post.Fighter ~= victim then
				continue
			end
			if post.Plan and post.Plan.StaysDown then
				return
			end
			task.wait(RULES.Dummy.RespawnSeconds)
			if not post.Gone and post.Fighter == victim then
				Fighters.remove(victim)
				enter(post)
			end
			return
		end
	end)
end

function Sparring.step(dt: number)
	for _, post in table.clone(posts) do
		local fighter = post.Fighter
		if post.Step and not post.Gone and fighter and Fighters.get(fighter.Id) == fighter then
			post.Step(dt)
		end
	end
end

return Sparring
