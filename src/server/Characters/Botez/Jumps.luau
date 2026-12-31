--!strict
--[[
	Jumps: sound that runs along the floor asks everybody it reaches the same question: were your feet on it? A player sees it
	a little later than we do, and their jump gets here later still. So whoever could jump is judged after that delay, and any
	moment in the air since then has saved them.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Ground = require("../../Body/Ground")
local Hits = require("../../Fight/Hits")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast
type Question = { Cast: Cast, Move: any, MoveId: string, Hit: any, Victim: Fighter, From: Vector3, Due: number }

local Network = Config.Feel.Network

local Jumps = {}

local function patience(victim: Fighter, most: number): number
	if not victim.Player or not FighterState.canAct(victim.State, Fighters.time(victim)) then
		return 0
	end
	return math.min(victim.Player:GetNetworkPing() + Network.SmoothingSeconds + Network.BodyDelaySeconds, most)
end

function Jumps.ask(cast: Cast, victim: Fighter, hit: any, from: Vector3)
	local fighter = cast.Fighter
	fighter.Memory.Jumps = fighter.Memory.Jumps or {}
	table.insert(
		fighter.Memory.Jumps,
		{
			Cast = cast,
			Move = cast.Move,
			MoveId = cast.MoveId,
			Hit = hit,
			Victim = victim,
			From = from,
			Due = Fighters.time(fighter) + patience(victim, cast.Params.JumpGraceSeconds or 0),
		} :: Question
	)
end

-- Every step of the fighter whose sound it is.
function Jumps.step(fighter: Fighter)
	local list: { Question } = fighter.Memory.Jumps or {}
	local now = Fighters.time(fighter)
	for i = #list, 1, -1 do
		local question = list[i]
		local victim = question.Victim
		if Ground.isAirborne(victim) then
			table.remove(list, i)
			question.Cast:Show("Jumped", { Victim = victim.Id })
		elseif now >= question.Due then
			table.remove(list, i)
			question.Cast.Landed[victim] = Hits.deal(fighter, victim, question.Hit, {
				Cast = question.Cast,
				MoveId = question.MoveId,
				Family = "Area",
				From = question.From,
			})
		end
	end
end

return Jumps
