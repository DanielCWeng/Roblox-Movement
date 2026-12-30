--!strict
--[[
	KingWalks: two people who walk at each other with their hands in their pockets. Owner: CORE_KIT.
	Called by the King Walk behaviours of Magnus and Hikaru while they walk. Numbers: Config.Fight.KingWalk.
]]

local Config = require("@game/ReplicatedStorage/Shared/Config")
local FightTypes = require("./FightTypes")
local Fighters = require("./Fighters")
local Hits = require("./Hits")
local Scenes = require("./Scenes")

type Fighter = FightTypes.Fighter
type Walk = { Cast: FightTypes.Cast, Since: number }

local RULES = Config.Fight.KingWalk

local KingWalks = {}

local walking: { [Fighter]: Walk } = {}

local function draw(a: Fighter, b: Fighter)
	local from, to = Fighters.feet(a).Position, Fighters.feet(b).Position
	local apart = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	local way = if apart.Magnitude > 0.5 then apart.Unit else Vector3.new(0, 0, -1)
	local scene = Scenes.play("Shared", "DoubleKingWalk", { a, b }, CFrame.lookAt(from, from + way))
	if not scene then
		return
	end
	scene:Mark("Hit")
	local middle = from:Lerp(to, 0.5)
	for _, other in Fighters.near(a.Arena, middle, RULES.BurstRadius) do
		if other ~= a and other ~= b then
			Fighters.setSafe(a, false) -- the scene keeps the two safe; their laughter still counts as a hit
			Hits.deal(a, other, RULES.Burst, { MoveId = "DoubleKingWalk", Family = "Area", From = middle })
			Fighters.setSafe(a, true)
		end
	end
	for fighter, side in { [a] = -1, [b] = 1 } :: { [Fighter]: number } do
		local at = middle + way * side * RULES.EndApart / 2
		Fighters.place(fighter, CFrame.lookAt(at, middle))
		Hits.heal(fighter, RULES.Heal)
	end
	Fighters.truce(a, b, scene.EndsAt - workspace:GetServerTimeNow() + RULES.TruceSeconds)
end

-- True if somebody else's King Walk is close enough in place and time. Then the shared scene DoubleKingWalk runs and
-- both casts are already over: the caller only has to return.
function KingWalks.meet(cast: FightTypes.Cast): boolean
	local fighter = cast.Fighter
	local known = walking[fighter]
	local mine: Walk = if known and known.Cast == cast then known else { Cast = cast, Since = os.clock() }
	if mine ~= known then
		walking[fighter] = mine
		cast.Maid:Add(function()
			if walking[fighter] == mine then
				walking[fighter] = nil
			end
		end)
	end
	for other, walk in walking do
		local apart = (other.Root.Position - fighter.Root.Position).Magnitude
		if
			other ~= fighter
			and other.Arena == fighter.Arena
			and apart <= RULES.ClashRange
			and math.abs(walk.Since - mine.Since) <= RULES.ClashWindowSeconds
		then
			-- Whoever set out first is the one who keeps a straight face for longer.
			local first = if walk.Since <= mine.Since then other else fighter
			task.spawn(draw, first, if first == other then fighter else other)
			return true
		end
	end
	return false
end

return KingWalks
