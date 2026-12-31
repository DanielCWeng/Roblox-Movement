--!strict
--[[
	Table: he knows about tables. A block that comes in time parries the shock of a Table Slam, which nobody else can do, and
	whoever slams one into his closed eyes gets his answer. Afterwards he can't believe it himself: he gets up, a hand over his mouth, and
	walks off a step. That is only a gesture: whatever he does next ends it.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local Fighters = require("../../Fight/Fighters")
local Guard = require("@game/ReplicatedStorage/Shared/Core/Guard")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Blow = FightTypes.Blow

local TABLES = { TableSlam = true, TableQuake = true }
local PATIENCE = 6 -- seconds in which he finds a quiet moment for it

local Table = {}

-- Asked before the blow is judged. Afterwards the guard has filled or is broken, so this is where one can still see if it was in time.
function Table.look(fighter: Fighter, moveId: string, frames: number)
	fighter.Memory.TableInTime = nil
	if TABLES[moveId] then
		local rule = table.clone(Config.Feel.Parry)
		rule.WindowFrames = frames
		local guard = fighter.Guard
		if Guard.isParryWindow(guard, Fighters.time(fighter), rule, Config.Feel.FPS) then
			fighter.Memory.TableInTime = guard.meter
		end
	end
end

function Table.parry(fighter: Fighter, blow: Blow)
	local meter: number? = fighter.Memory.TableInTime
	fighter.Memory.TableInTime = nil
	if meter and TABLES[blow.MoveId] and (blow.Outcome == "Blocked" or blow.Outcome == "GuardBreak") then
		blow.Outcome, blow.Damage = "Parried", 0
		fighter.Guard.meter = meter
		Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = "TableSaved" })
	end
end

function Table.after(fighter: Fighter, blow: Blow)
	if TABLES[blow.MoveId] and (blow.Outcome == "Parried" or blow.Outcome == "Countered") then
		Events.Deed:Fire(fighter, "MindTheTable", 1)
		fighter.Memory.Disbelief = Fighters.time(fighter) + PATIENCE
	end
end

function Table.step(fighter: Fighter)
	local untilTime: number? = fighter.Memory.Disbelief
	if not untilTime then
		return
	end
	local now = Fighters.time(fighter)
	if now >= untilTime then
		fighter.Memory.Disbelief = nil
	elseif not fighter.Cast and not fighter.Guard.blocking and FighterState.canAct(fighter.State, now) then
		fighter.Memory.Disbelief = nil
		Tell.near(fighter, { Kind = "Show", Fighter = fighter.Id, Cast = 0, Cue = "Disbelief" })
		Tell.near(fighter, { Kind = "Say", Fighter = fighter.Id, Line = "TableWon" })
	end
end

return Table
