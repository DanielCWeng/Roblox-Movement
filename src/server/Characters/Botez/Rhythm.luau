--!strict
--[[
	Rhythm: the beat the little sister fights on. A clap is its first count; everybody counts on from there by themselves, from
	the attribute "BeatAt" on the model (server time). Hits that land on it are harder and hold longer.
]]

local Beat = require("@game/ReplicatedStorage/Shared/Core/Beat")
local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("../../Fight/FightTypes")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter

local RULES: any = Characters.get("Botez").Passive.Params
local WINDOW = RULES.WindowFrames / Config.Feel.FPS

local Rhythm = {}

function Rhythm.start(fighter: Fighter)
	fighter.Memory.BeatAt = Tell.now()
	fighter.Model:SetAttribute("BeatAt", fighter.Memory.BeatAt)
end

function Rhythm.isOn(fighter: Fighter): boolean
	local at = fighter.Memory.BeatAt
	return at ~= nil and Beat.isOn(Tell.now(), at, RULES.BeatSeconds, WINDOW)
end

-- Server time of the count-th beat from now.
function Rhythm.after(fighter: Fighter, count: number): number
	local now = Tell.now()
	return Beat.after(now, fighter.Memory.BeatAt or now, RULES.BeatSeconds, count, WINDOW)
end

-- Before a blow of hers lands.
function Rhythm.sharpen(fighter: Fighter, blow: FightTypes.Blow)
	if fighter.Style ~= "Younger" or blow.Outcome ~= "Hit" or blow.Damage <= 0 or not Rhythm.isOn(fighter) then
		return
	elseif MoveClass.of(blow.MoveId) ~= "M1" and not table.find(RULES.Moves, blow.MoveId) then
		return
	end
	blow.Damage += math.min(blow.Damage * RULES.Share, RULES.MostExtra)
	if blow.Hit.Stun then
		blow.Hit.Stun += RULES.StunFrames
	end
	Tell.near(fighter, {
		Kind = "Show",
		Fighter = fighter.Id,
		Cast = 0,
		Cue = "OnBeat",
		Data = { Victim = blow.Victim.Id },
	})
end

return Rhythm
