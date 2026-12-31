--!strict
--[[
	SecretSystem: the nine secrets, the bell and everything else on the map one can put a hand on.
	docs/v3/MAP.md, section 6. Whoever finds something: Events.SecretFound; what that earns is up to Modes.
	Telescope, busts and bay boards only matter to the player who uses them: client/World/PromptSystem answers those.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local Breaks = require("./Breaks")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../Events")
local FightTypes = require("../Fight/FightTypes")
local Fighters = require("../Fight/Fighters")
local Names = require("@game/ReplicatedStorage/Shared/Names")
local Net = require("@game/ReplicatedStorage/Shared/Net")
local Prompts = require("./Prompts")
local Things = require("../Fight/Things")

type Fighter = FightTypes.Fighter

local PLAN = Config.Place
local BELL_EVERY = 60 -- seconds
local LOOK_EVERY = 0.5
local HIT_MEMORY = 8 -- seconds in which the four hits on the rook have to follow each other
local TILT = math.rad(9)

local found: { [Player]: { [string]: boolean } } = {}

local function find(player: Player?, secret: string)
	if not player then
		return
	end
	local own = found[player] or {}
	found[player] = own
	if not own[secret] then
		own[secret] = true
		Events.SecretFound:Fire(player, secret)
		Net.tell("World", { player }, { Kind = "Cue", Name = "Secret", Data = { Id = secret } })
	end
end

------------------------------------------------------------------------------------------------
-- Things with a prompt
------------------------------------------------------------------------------------------------

local rangAt = -math.huge

local function drawerFloor(): Vector3
	local at = PLAN.Drawer.At
	return Vector3.new(at[1], at[2], at[3])
end

-- The scenes of Districts/Riddles: a piece moves or tips over, and after a while all is as it was.
local busy: { [string]: boolean } = {}

local function riddle(id: string): (Fighter, BasePart) -> ()
	return function(fighter, part)
		find(fighter.Player, id)
		if busy[id] then
			return
		end
		busy[id] = true
		local before: { [Model]: CFrame } = {}
		for _, item in CollectionService:GetTagged("Riddle") do
			if item:GetAttribute("Riddle") == id then
				local model = item :: Model
				before[model] = model:GetPivot()
				model:PivotTo((item:GetAttribute("Goal") :: CFrame) * model:GetPivot())
			end
		end
		Net.tell("World", nil, { Kind = "Cue", Name = "RookKnock", Data = { At = part.Position, Count = 1 } })
		task.delay(PLAN.Riddles.BackSeconds, function()
			for model, at in before do
				model:PivotTo(at)
			end
			busy[id] = nil
		end)
	end
end

-- The drawer has one sock, the lost property of the subway the other. For a while they are together again.
local PAIR_SECONDS = 120
local pair: { { Model: Model, Home: Instance } } = {} -- the one in the subway, then its place in the drawer

local function socks()
	for i, tag in { "OtherSock", "SecondSock" } do
		local model = CollectionService:GetTagged(tag)[1] :: Model
		pair[i] = { Model = model, Home = model.Parent :: Instance }
	end
	pair[2].Model.Parent = nil
end

local function pairUp(fighter: Fighter)
	local lost, drawer = pair[1], pair[2]
	if not lost.Model.Parent then
		return
	end
	lost.Model.Parent, drawer.Model.Parent = nil, drawer.Home
	if fighter.Player then
		Net.tell("World", { fighter.Player }, { Kind = "Cue", Name = "Sock" })
	end
	task.delay(PAIR_SECONDS, function()
		lost.Model.Parent, drawer.Model.Parent = lost.Home, nil
	end)
end

local uses: { [string]: (Fighter, BasePart) -> () } = {
	Hatch = function(fighter)
		Fighters.place(fighter, CFrame.new(drawerFloor() + Vector3.new(0, 0, 3)))
		find(fighter.Player, "UnderTheTable")
	end,
	Ladder = function(fighter)
		local park = PLAN.Districts.Park.At
		local hatch = CollectionService:GetTagged("Interest")
		for _, part in hatch do
			if part:GetAttribute("Kind") == "Hatch" then
				local at = (part :: BasePart).Position
				local toPark = Vector3.new(park[1] - at.X, 0, 0).Unit
				Fighters.place(fighter, CFrame.new(Vector3.new(at.X, 0, at.Z) + toPark * 9 - Vector3.new(0, 0, 4)))
			end
		end
	end,
	LastPage = function(fighter, part)
		find(fighter.Player, "LastPage")
		Net.tell("World", nil, { Kind = "Cue", Name = "LastPage", Data = { At = part.CFrame } })
	end,
	MateInOne = riddle("MateInOne"),
	Stalemate = riddle("Stalemate"),
	Resigned = riddle("Resigned"),
	Sock = pairUp,
	Bell = function(_, part)
		if os.clock() - rangAt >= BELL_EVERY then
			rangAt = os.clock()
			Net.tell("World", nil, { Kind = "Cue", Name = "TowerBell", Data = { At = part.Position } })
		end
	end,
}

local function objectOf(part: Instance): string?
	local character = part:GetAttribute("Character")
	if character then
		return Names.text(Characters.get(character :: string).Name)
	end
	local bay = part:GetAttribute("Bay")
	return if bay then PLAN.Training.Bays[bay :: number].Dummy else nil
end

local function hands()
	for _, part in CollectionService:GetTagged("Interest") do
		local kind = part:GetAttribute("Kind") :: string
		local prompt = Prompts.make(part :: BasePart, kind, objectOf(part))
		local use = uses[kind]
		if use then
			prompt.Triggered:Connect(function(player)
				local fighter = Fighters.ofPlayer(player)
				if fighter and not fighter.State.dead then
					use(fighter, part :: BasePart)
				end
			end)
		end
	end
end

------------------------------------------------------------------------------------------------
-- The crooked rook
------------------------------------------------------------------------------------------------

local function rooks()
	local all: { [Model]: { Straight: CFrame, Crooked: boolean } } = {}
	local wrong: Model? = nil
	for _, item in CollectionService:GetTagged("CornerRook") do
		local model = item :: Model
		local crooked = model:GetAttribute("Crooked") == true
		local at = model:GetPivot()
		all[model] = { Straight = if crooked then CFrame.new(at.Position) else at, Crooked = crooked }
		if crooked then
			wrong = model
		end
	end
	if not wrong then
		return
	end
	local home = all[wrong].Straight
	local crookedAt = wrong:GetPivot()
	local hits, lastHit, straight = 0, 0, false

	local function straighten()
		straight = true
		for model, one in all do
			model:PivotTo(if one.Crooked then one.Straight else one.Straight * CFrame.Angles(TILT, 0, -TILT * 0.6))
		end
		Net.tell("World", nil, { Kind = "Cue", Name = "Rooks", Data = { At = home.Position } })
		task.delay(PLAN.CrookedRook.StraightSeconds, function()
			straight = false
			for model, one in all do
				model:PivotTo(if one.Crooked then crookedAt else one.Straight)
			end
			Net.tell("World", nil, { Kind = "Cue", Name = "Rooks", Data = { At = home.Position } })
		end)
	end

	Things.add({
		Arena = "Town",
		At = home,
		Radius = PLAN.CornerRooks.Height * 0.28,
		Height = PLAN.CornerRooks.Height,
		Struck = function(by, _, at)
			if straight or by.Root.Position.Z < home.Position.Z then
				return -- it leans to the south: from the other side one only makes it worse
			end
			local now = os.clock()
			hits = if now - lastHit > HIT_MEMORY then 1 else hits + 1
			lastHit = now
			Net.tell("World", nil, { Kind = "Cue", Name = "RookKnock", Data = { At = at, Count = hits } })
			if hits >= PLAN.CrookedRook.Hits then
				hits = 0
				straighten()
				find(by.Player, "WrongRook")
			end
		end,
	})
end

------------------------------------------------------------------------------------------------
-- Places one has to be in
------------------------------------------------------------------------------------------------

local function inside(at: Vector3, middle: { number }, half: Vector3, low: number): boolean
	return math.abs(at.X - middle[1]) < half.X
		and math.abs(at.Z - middle[2]) < half.Z
		and at.Y > low
		and at.Y < low + half.Y * 2
end

-- A walk along one file of the Board, from the first rank to the last, at the pace of a pawn.
type March = { File: number, From: number, At: number }
local marches: { [Player]: March } = {}

local function march(player: Player, at: Vector3)
	local size, squares = PLAN.Board.SquareSize, PLAN.Board.Squares
	local file = math.floor(at.X / size + squares / 2) + 1
	local rank = math.floor(at.Z / size + squares / 2) + 1
	if file < 1 or file > squares or rank < 1 or rank > squares or at.Y > 12 then
		marches[player] = nil
		return
	end
	local own = marches[player]
	local isEdge = rank == 1 or rank == squares
	if own and own.File == file then
		if isEdge and rank ~= own.From then
			local took = os.clock() - own.At
			marches[player] = nil
			if took >= PLAN.Promotion.LeastSeconds and took <= PLAN.Promotion.MostSeconds then
				find(player, "Promotion")
			end
		elseif rank == own.From then
			own.At = os.clock() -- still at the start
		end
	else
		marches[player] = if isEdge then { File = file, From = rank, At = os.clock() } else nil :: any
	end
end

local lampsOut = false
local reading: { [Player]: number } = {}

local function showWriting(on: boolean)
	for _, wall in CollectionService:GetTagged("ColdWriting") do
		local label = wall:FindFirstChildWhichIsA("TextLabel", true)
		if label then
			label.TextTransparency = if on then 0 else 1
		end
	end
end

local function lampsAreOut(): boolean
	for i = 1, 4 do
		local lamp = Breaks.named(`ColdLamp{i}`)
		if not lamp or Breaks.isWhole(lamp) then
			return false
		end
	end
	return true
end

local function look()
	local out = lampsAreOut()
	if out ~= lampsOut then
		lampsOut = out
		showWriting(out)
	end
	for _, player in Players:GetPlayers() do
		local fighter = Fighters.ofPlayer(player)
		if not fighter or fighter.Arena ~= "Town" then
			continue
		end
		local at = fighter.Root.Position
		march(player, at)
		if inside(at, PLAN.Districts.ClockTower.At, Vector3.new(10, 9, 10), 19) then
			find(player, "TowerWeights")
		end
		if out and inside(at, PLAN.Districts.ColdHall.At, Vector3.new(26, 7, 20), 0) then
			reading[player] = (reading[player] or 0) + LOOK_EVERY
			if reading[player] >= PLAN.ColdLight.ReadSeconds then
				find(player, "ColdLight")
			end
		end
	end
end

return {
	Needs = { "PlaceSystem", "BreakSystem" },
	start = function()
		hands()
		if not PLAN.Empty then
			socks()
		end
		rooks()
		Players.PlayerRemoving:Connect(function(player)
			found[player], reading[player], marches[player] = nil, nil, nil
		end)
		while true do
			task.wait(LOOK_EVERY)
			look()
		end
	end,
}
