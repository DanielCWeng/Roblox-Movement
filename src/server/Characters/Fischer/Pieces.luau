--!strict
--[[
	Pieces: which of his two pieces he fights with. The piece decides his punches (fighter.Style) and his first two skills.
	Right after a hit the change is nearly instant and takes time off everything else: the reason to change often.
]]

local Awakenings = require("../../Fight/Awakenings")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")
local Moves = require("../../Fight/Moves")
local Tell = require("../../Fight/Tell")

type Fighter = FightTypes.Fighter
type Cast = FightTypes.Cast

local FIRST = "Bishop"
local OTHER = { Bishop = "Rook", Rook = "Bishop" } :: { [string]: string }
local NOT_SKILLS = { Dash = true, FrontDash = true, ChaseDash = true, SwapPiece = true }

local Pieces = {}

-- The four buttons as they are now: by piece or awake, and while his queen stands somewhere she can be followed.
function Pieces.arrange(fighter: Fighter)
	local character = fighter.Character
	local slots = if Awakenings.isAwake(fighter)
		then character.Awakening.Slots
		else ((character.Styles :: any)[fighter.Style :: string]).Slots
	fighter.Slots = table.clone(slots)
	local queen = table.find(fighter.Slots, "TheQueen")
	if queen and fighter.Memory.Queen then
		fighter.Slots[queen] = "AfterTheQueen"
	end
end

function Pieces.hold(fighter: Fighter, piece: string?)
	fighter.Style = piece or FIRST
	fighter.Model:SetAttribute("Style", fighter.Style) -- the costume shows it
	Pieces.arrange(fighter)
end

function Pieces.remember(fighter: Fighter)
	fighter.Memory.HitAt = Fighters.time(fighter)
end

local function justHit(fighter: Fighter, params: { [string]: any }): boolean
	local at = fighter.Memory.HitAt
	return at ~= nil and (Fighters.time(fighter) - at) * 60 <= params.QuickWithinFrames
end

-- Before the first frame: is this the quick one?
function Pieces.prepare(fighter: Fighter, cast: Cast)
	local params = cast.Params
	local always = Awakenings.isAwake(fighter) and (fighter.Character.Awakening.Params :: any).SwapAlwaysQuick
	if always or justHit(fighter, params) then
		cast.Move.Startup = params.QuickStartup
		cast.Move.Cooldown = params.QuickCooldown
	end
end

local function shorten(fighter: Fighter, seconds: number)
	local now = Fighters.time(fighter)
	for key in table.clone(fighter.Cooldowns.readyAt) do
		local left = Cooldowns.remaining(fighter.Cooldowns, key, now)
		if left > 0 and not NOT_SKILLS[key] then
			Cooldowns.refund(fighter.Cooldowns, key, seconds)
			left = math.max(0, left - seconds)
			Tell.vitals(fighter, { Kind = "Cooldown", Move = key, EndsAt = Tell.now() + left, Seconds = left })
		end
	end
end

function Pieces.swap(cast: Cast)
	local fighter, params = cast.Fighter, cast.Params
	local afterHit = justHit(fighter, params)
	cast:Startup()
	if afterHit then
		fighter.Memory.HitAt = nil -- one hit pays for one change
		shorten(fighter, params.CooldownCut)
	end
	Pieces.hold(fighter, OTHER[fighter.Style :: string])
	cast:Show("Swapped", { Piece = fighter.Style, AfterHit = afterHit })
	cast:Recover()
end

-- For whoever steers a body without a player.
function Pieces.isSwapFree(fighter: Fighter): boolean
	return justHit(fighter, fighter.Character.Moves.SwapPiece.Params :: any)
		and Cooldowns.isReady(fighter.Cooldowns, "SwapPiece", Fighters.time(fighter))
		and (fighter.Cast == nil or not Moves.mayCancel(fighter, "M1"))
end

return Pieces
