--!strict
--[[
	Sparring: what Modes may ask of the dummies and partners. Owner: CORE_KIT. Whether this player may ask is
	decided before, in Modes.
]]

local FightTypes = require("../Fight/FightTypes")

type Fighter = FightTypes.Fighter

export type Partner = {
	Character: string,
	Difficulty: string,
	At: CFrame,
	Name: string?,
	Arena: string?,
	Target: Fighter?,
}

local Sparring = {}

-- bay: 1 to 4, Config.Place.Training.Bays. mode: one of Config.Practice.Dummy.Modes.
function Sparring.setDummy(_bay: number, _mode: string) end

-- A partner that fights Target, or without one whoever comes near. It goes through InputIntake like a player.
function Sparring.addPartner(_partner: Partner): Fighter?
	return nil
end

function Sparring.removePartner(_fighter: Fighter) end

return Sparring
