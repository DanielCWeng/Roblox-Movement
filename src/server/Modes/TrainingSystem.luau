--!strict
--[[
	TrainingSystem: the boards at the practice bays: what the dummy does, the partner, help for oneself. Owner: MODES.
	docs/v3/GAME.md, section 7. Everything only for the bay one stands in, and for oneself; it ends when one walks out.
]]

local Asks = require("./Asks")
local Awakenings = require("../Fight/Awakenings")
local Bays = require("./Bays")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Publish = require("./Publish")
local Sessions = require("./Sessions")
local Sparring = require("../Sparring/Sparring")
local Tell = require("../Fight/Tell")

type Fighter = FightTypes.Fighter
type Session = Sessions.Session

local RULES = Config.Game.Practice
local PARTNER = "Sparring"

local emptySince: { [number]: number } = {}

local function usual(bay: number): Bays.Plan
	return {
		Dummy = Config.Place.Training.Bays[bay].Dummy,
		Difficulty = Config.Practice.Sparring.DefaultDifficulty,
		Character = Config.Game.Spawn.FirstCharacter,
	}
end

local function show(fighter: Fighter)
	local player = fighter.Player
	if not player then
		return
	end
	local bay = Bays.of(fighter)
	if not bay then
		Publish.set(player, "Training", {})
		return
	end
	local plan = Bays.Plans[bay]
	local partner = Bays.wants(player)
	Publish.set(player, "Training", {
		InBay = bay,
		Mine = Bays.isFirst(fighter),
		Dummy = plan.Dummy,
		Difficulty = if plan.Dummy == PARTNER then plan.Difficulty else nil,
		Character = plan.Character,
		Options = table.clone(fighter.Training),
		TogetherWith = if partner then partner.UserId else nil, -- whom one would like to practise with
		Together = partner ~= nil and Bays.wants(partner) == player,
	})
end

local function showBay(bay: number)
	for _, fighter in Fighters.all() do
		if Bays.of(fighter) == bay then
			show(fighter)
		end
	end
end

local function put(bay: number, plan: Bays.Plan)
	Bays.Plans[bay] = plan
	if plan.Dummy == PARTNER then
		Sparring.setBayPartner(bay, plan.Character, plan.Difficulty)
	else
		Sparring.setDummy(bay, plan.Dummy)
	end
	showBay(bay)
end

-- The bay this player may arrange, and what stands there now.
local function mine(session: Session): (number?, Bays.Plan?)
	local fighter = Fighters.ofPlayer(session.Player)
	local bay = fighter and Bays.of(fighter)
	if not fighter or not bay or fighter.State.dead then
		return nil, nil
	elseif not Bays.isFirst(fighter) then
		Publish.refuse(session.Player, "Somebody was here first. Three more bays next door.")
		return nil, nil
	end
	return bay, table.clone(Bays.Plans[bay])
end

local function dummy(session: Session, mode: string)
	if table.find(Config.Practice.Dummy.Modes, mode) then
		local bay, plan = mine(session)
		if bay and plan then
			plan.Dummy = mode
			put(bay, plan)
		end
	end
end

local function sparring(session: Session, wish: string)
	local bay, plan = mine(session)
	if not bay or not plan then
		return
	elseif wish == "Stop" then
		local sign = usual(bay).Dummy
		plan.Dummy = if sign == PARTNER then "Stand" else sign
	elseif Config.Practice.Sparring.Difficulties[wish] then
		plan.Dummy, plan.Difficulty = PARTNER, wish
	else
		return
	end
	put(bay, plan)
end

local function sparringCharacter(session: Session, id: string)
	if Characters.has(id) and Characters.get(id).Order then
		local bay, plan = mine(session)
		if bay and plan then
			plan.Dummy, plan.Character = PARTNER, id
			put(bay, plan)
		end
	end
end

local function setMeter(fighter: Fighter, eval: number)
	fighter.Eval.value = eval
	fighter.Model:SetAttribute("Eval", eval)
	Tell.vitals(fighter, { Kind = "Meter", Eval = eval, Score = fighter.Score })
end

-- Whoever walks out leaves everything there: no awakening for free in the streets.
local function endHelp(fighter: Fighter)
	if next(fighter.Training) ~= nil then
		table.clear(fighter.Training)
		Awakenings.stop(fighter)
		fighter.Score = 0
		setMeter(fighter, 0)
	end
end

-- The bar shows what the option promises: full, and full again after every awakening. Fischer counts points instead.
local function refill()
	for _, fighter in Fighters.all() do
		if fighter.Training.FullMeter and not Awakenings.isAwake(fighter) then
			local points = fighter.Character.Passive.Params.PointsToAwaken
			local isShort = if fighter.Character.Meter == "Score" and points
				then fighter.Score < points
				else fighter.Eval.value < Config.Fight.Eval.Max
			if isShort then
				fighter.Score = points or 0
				setMeter(fighter, Config.Fight.Eval.Max)
			end
		end
	end
end

local function option(session: Session, name: string)
	local fighter = Fighters.ofPlayer(session.Player)
	if fighter and Bays.of(fighter) and Bays.isPractice(fighter) and table.find(RULES.Options, name) then
		fighter.Training[name] = if fighter.Training[name] then nil :: any else true
		if name == "FullMeter" and not fighter.Training.FullMeter and not Awakenings.isAwake(fighter) then
			fighter.Score = 0
			setMeter(fighter, 0)
		end
		show(fighter)
	end
end

local function practiseTogether(session: Session)
	local player = session.Player
	local own = Fighters.ofPlayer(player)
	if not own or not Bays.of(own) then
		return
	end
	local had = Bays.wants(player)
	local other = Bays.practiseTogether(player)
	if not other and not had then
		Publish.refuse(player, "Nobody else is in this bay.")
	end
	showBay(Bays.of(own) :: number)
end

local function tidy()
	local now = os.clock()
	for bay in Bays.Plans do
		if not Bays.isEmpty(bay) then
			emptySince[bay] = nil :: any
		else
			local since = emptySince[bay] or now
			emptySince[bay] = since
			local sign, plan = usual(bay), Bays.Plans[bay]
			local isUsual = plan.Dummy == sign.Dummy
				and plan.Character == sign.Character
				and plan.Difficulty == sign.Difficulty
			if not isUsual and now - since >= RULES.TidyAfterSeconds then
				put(bay, sign)
			end
		end
	end
end

return {
	Needs = { "JoinSystem", "SparringSystem" },
	init = function()
		for bay in Config.Place.Training.Bays do
			Bays.Plans[bay] = usual(bay)
		end
		Bays.watch()
		Bays.Moved = function(fighter, bay, before)
			if not fighter.Player then
				return
			end
			if not bay then
				endHelp(fighter)
			end
			show(fighter)
			if before then
				task.defer(showBay, before) -- somebody else may be the first now
			end
		end
		Sessions.Leaving:Connect(function(session)
			Bays.forget(session.Player)
		end)

		Asks.on("Dummy", "Text", dummy)
		Asks.on("Sparring", "Text", sparring)
		Asks.on("SparringCharacter", "Text", sparringCharacter)
		Asks.on("TrainingOption", "Text", option)
		Asks.on("PracticeTogether", "None", practiseTogether)
	end,
	start = function()
		while true do
			task.wait(RULES.LookEverySeconds)
			Bays.look()
			refill()
			tidy()
		end
	end,
}
