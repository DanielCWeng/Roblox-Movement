--!strict
--[[
	Summons: what all of his helpers have in common. They hit for him from where they are, they are the ones who suffer when
	somebody parries them, and each knight that gives itself up leaves a wreath.
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Events = require("../../Events")
local FightTypes = require("../../Fight/FightTypes")
local Hits = require("../../Fight/Hits")
local Types = require("@game/ReplicatedStorage/Shared/Types")

type Fighter = FightTypes.Fighter

local LEGACY_MAX: number = Characters.get("Witty").Passive.Params.LegacyMax

local Summons = {}

local striking, wasParried = false, false

-- Returns the outcome. "Parried" is the helper's bad luck: its owner may be fifty studs away and doesn't even stagger.
-- moveId: for helpers whose cast has turned into another move since.
function Summons.deal(cast: FightTypes.Cast, victim: Fighter, hit: Types.Hit, from: Vector3, moveId: string?): string
	striking, wasParried = true, false
	local outcome = Hits.deal(cast.Fighter, victim, hit, {
		MoveId = moveId or cast.MoveId,
		Cast = cast,
		Family = "Summon",
		From = from,
	})
	striking = false
	return if wasParried then "Parried" else outcome
end

-- From the kit's BeforeHit.
function Summons.judge(blow: FightTypes.Blow)
	if striking and blow.Outcome == "Parried" then
		wasParried = true
		blow.Outcome = "Dodged"
	end
end

function Summons.connected(outcome: string): boolean
	return outcome == "Hit" or outcome == "GuardBreak"
end

-- Knights given since the last K.O. The Mothership counts them; the wreaths under his health bar are the attribute.
function Summons.given(fighter: Fighter): number
	return fighter.Memory.Given or 0
end

function Summons.sacrifice(fighter: Fighter)
	fighter.Memory.Given = Summons.given(fighter) + 1
	Summons.setLegacy(fighter, (fighter.Memory.Legacy or 0) + 1)
	Events.Deed:Fire(fighter, "Unionised", 1)
end

function Summons.setLegacy(fighter: Fighter, count: number)
	fighter.Memory.Legacy = math.min(count, LEGACY_MAX)
	fighter.Model:SetAttribute("Legacy", fighter.Memory.Legacy)
end

return Summons
