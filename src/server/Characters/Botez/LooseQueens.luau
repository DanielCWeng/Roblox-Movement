--!strict
--[[
	LooseQueens: queens that hit nobody. One lies where she fell for a while, and anybody can pick her up, carry her slowly
	and throw her once: with a punch or the button on the prompt, like the pawns of the map (World/Throwables). Whoever is hit
	drops her. She goes home with the sisters she belongs to.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Pace = require("../../Body/Pace")
local Projectiles = require("../../Fight/Projectiles")
local Prompts = require("../../World/Prompts")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter

export type Queen = {
	Id: number,
	Owner: Fighter,
	Params: any,
	At: Vector3,
	Arena: string,
	Until: number, -- the owner's time
	Spot: BasePart, -- carries the prompt; nobody sees it
	By: Fighter?, -- who carries her
	Prompt: ProximityPrompt?, -- theirs, to throw
}

local MOVE_ID = "GambitBack"
local FLOOR_REACH = 80
local CARRY_PACE = 0.7
local LET_GO = 4 -- frames into the punch at which the hands are in front
local HANDS = Vector3.new(0, 3.2, 0)
-- This cue is in the sisters' own effects, whoever throws.
local LOOK = "Botez/GambitShot"

local LooseQueens = {}

local all: { Queen } = {}
local lastId, casts = 0, 0

function LooseQueens.all(): { Queen }
	return all
end

function LooseQueens.carriedBy(fighter: Fighter): Queen?
	for _, queen in all do
		if queen.By == fighter then
			return queen
		end
	end
	return nil
end

local function show(queen: Queen, cue: string, data: { [string]: any })
	data.Queen = queen.Id
	Tell.near(queen.Owner, { Kind = "Show", Fighter = queen.Owner.Id, Cast = 0, Cue = cue, Data = data })
end

local function letGo(queen: Queen)
	local by = queen.By
	queen.By = nil
	if queen.Prompt then
		queen.Prompt:Destroy()
		queen.Prompt = nil
	end
	if by then
		Pace.set(by, "Queen", 1)
	end
end

local function remove(queen: Queen, reason: string)
	local index = table.find(all, queen)
	if index then
		table.remove(all, index)
		letGo(queen)
		queen.Spot:Destroy()
		show(queen, "QueenGone", { Reason = reason })
	end
end

------------------------------------------------------------------------------------------------
-- Taking and throwing
------------------------------------------------------------------------------------------------

function LooseQueens.throw(fighter: Fighter): boolean
	local queen = LooseQueens.carriedBy(fighter)
	if not queen then
		return false
	end
	remove(queen, "Thrown")
	local params, look = queen.Params, fighter.Aim.Look
	local from = fighter.Root.Position + HANDS + Vector3.new(look.X, 0, look.Z) * 1.5
	local toward = fighter.Aim.Point - from
	local direction = if toward.Magnitude > 8 and toward.Unit:Dot(look) > 0.8 then toward.Unit else look
	casts += 1
	-- A shot belongs to a cast. This one may be nobody's move, so it gets one that only knows what a shot asks for.
	local move = {
		Name = "Queen",
		Kind = "Shot",
		Family = "Projectile",
		Startup = 0,
		Active = 1,
		Recovery = 0,
		Hit = params.Back,
	}
	local cast: any = {
		Id = -3e6 - casts,
		Fighter = fighter,
		MoveId = MOVE_ID,
		Move = move,
		Params = {},
		Landed = {},
		Aim = fighter.Aim,
	}
	Projectiles.shoot(cast, {
		From = CFrame.lookAlong(from, direction) * CFrame.Angles(math.rad(params.Lift), 0, 0),
		Speed = params.Speed,
		Range = params.Range,
		Radius = params.Radius,
		Hit = params.Back,
		Gravity = params.Gravity,
		Look = LOOK,
	})
	return true
end

local function mayTake(fighter: Fighter, queen: Queen): boolean
	local way = queen.At - fighter.Root.Position
	return not queen.By
		and not fighter.Cast
		and not fighter.Safe
		and fighter.Arena == queen.Arena
		and way.Magnitude <= queen.Params.PickWithin
		and FighterState.canAct(fighter.State, Fighters.time(fighter))
		and not LooseQueens.carriedBy(fighter)
end

function LooseQueens.take(fighter: Fighter, queen: Queen): boolean
	if not mayTake(fighter, queen) then
		return false
	end
	local player = fighter.Player
	queen.By = fighter
	queen.Until = math.max(queen.Until, Fighters.time(queen.Owner) + queen.Params.CarrySeconds)
	queen.Spot.Parent = nil
	Pace.set(fighter, "Queen", CARRY_PACE)
	if player then
		local prompt = Prompts.make(fighter.Root, "ThrowQueen")
		prompt:SetAttribute("For", player.UserId) -- everybody else's client hides it (client/World/PromptSystem)
		prompt.Triggered:Connect(function(by)
			if by == player then
				LooseQueens.throw(fighter)
			end
		end)
		queen.Prompt = prompt
	end
	show(queen, "QueenTaken", { By = fighter.Id })
	if fighter ~= queen.Owner then
		Tell.near(queen.Owner, { Kind = "Say", Fighter = queen.Owner.Id, Line = "QueenBack" })
	end
	return true
end

local function drop(queen: Queen)
	local by = queen.By
	if by then
		local floor = Ground.under(by.Root.Position, FLOOR_REACH)
		letGo(queen)
		queen.At = floor or by.Root.Position
		queen.Spot.CFrame = CFrame.new(queen.At + Vector3.yAxis)
		queen.Spot.Parent = workspace
		show(queen, "QueenLies", { At = queen.At })
	end
end

------------------------------------------------------------------------------------------------
-- Lying there
------------------------------------------------------------------------------------------------

function LooseQueens.lay(owner: Fighter, at: Vector3, params: any)
	local floor = Ground.under(at + Vector3.yAxis, FLOOR_REACH)
	if not floor then
		return -- over the edge of the table
	end
	lastId += 1
	local spot = Instance.new("Part")
	spot.Name = "LooseQueen"
	spot.Size = Vector3.one
	spot.Anchored, spot.CanCollide, spot.CanQuery, spot.CanTouch = true, false, false, false
	spot.Transparency = 1
	spot.CFrame = CFrame.new(floor + Vector3.yAxis)
	spot:SetAttribute("Arena", owner.Arena)
	local queen: Queen = {
		Id = lastId,
		Owner = owner,
		Params = params,
		At = floor,
		Arena = owner.Arena,
		Until = Fighters.time(owner) + params.LiesSeconds,
		Spot = spot,
		By = nil,
		Prompt = nil,
	}
	table.insert(all, queen)
	local prompt = Prompts.make(spot, "Queen")
	prompt.MaxActivationDistance = params.PickWithin
	prompt.HoldDuration = params.PickHeldSeconds
	prompt.Triggered:Connect(function(player)
		local fighter = Fighters.ofPlayer(player)
		if fighter then
			LooseQueens.take(fighter, queen)
		end
	end)
	spot.Parent = workspace
	owner.Maid:Add(function()
		remove(queen, "Home")
	end)
	show(queen, "QueenLies", { At = floor, Falls = true })
end

-- Every step of the sisters she belongs to.
function LooseQueens.step(owner: Fighter)
	for i = #all, 1, -1 do
		local queen = all[i]
		local by = queen.By
		if queen.Owner ~= owner then
			continue
		elseif by and (by.State.dead or by.Arena ~= queen.Arena or Fighters.get(by.Id) ~= by) then
			drop(queen)
		end
		if Fighters.time(owner) >= queen.Until then
			remove(queen, "Time")
		end
	end
end

Events.MoveStarted:Connect(function(cast)
	local queen = LooseQueens.carriedBy(cast.Fighter)
	if not queen then
		return
	elseif MoveClass.of(cast.MoveId) == "M1" then
		task.wait(LET_GO / Config.Feel.FPS)
		LooseQueens.throw(cast.Fighter)
	else
		drop(queen)
	end
end)

Events.HitLanded:Connect(function(blow)
	local queen = LooseQueens.carriedBy(blow.Victim)
	if queen and (blow.Outcome == "Hit" or blow.Outcome == "GuardBreak") then
		drop(queen)
	end
end)

return LooseQueens
