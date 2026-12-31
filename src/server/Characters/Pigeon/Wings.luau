--!strict
--[[
	Wings: Knock Them Over and Every Last Piece. The wing throws whoever is in front of it, and pieces fly on from it in a fan:
	more of them with a board near. Nobody is hit twice by the same sweep.
]]

local CollectionService = game:GetService("CollectionService")

local FightTypes = require("../../Fight/FightTypes")
local Fighters = require("../../Fight/Fighters")

type Cast = FightTypes.Cast

local KINDS = { "Pawn", "Rook", "Pawn", "Knight", "King", "Bishop", "Pawn", "Queen", "Pawn" }
local OUT = 2.4 -- studs in front of its middle where they start
local UP = 9 -- degrees they rise at first

local Wings = {}

-- A board of the map with a game on it, as near as this?
function Wings.boardNear(at: Vector3, studs: number): boolean
	for _, board in CollectionService:GetTagged("InPlay") do
		if board:IsA("BasePart") and (board.Position - at).Magnitude <= studs then
			return true
		end
	end
	return false
end

local function throwPieces(cast: Cast, count: number)
	local params = cast.Params
	local shot = params.Shot
	local from = CFrame.new(cast:Here().Position) * CFrame.lookAt(Vector3.zero, cast:Here().LookVector)
	for i = 1, count do
		local turn = math.rad((i - (count + 1) / 2) * params.FanDegrees)
		cast:Shoot({
			From = from * CFrame.Angles(0, -turn, 0) * CFrame.new(0, 0.2, -OUT) * CFrame.Angles(math.rad(UP), 0, 0),
			Speed = shot.Speed,
			Range = shot.Range,
			Radius = shot.Radius,
			Gravity = shot.Gravity,
			Hit = params.Piece,
			Look = "Flying" .. KINDS[(i - 1) % #KINDS + 1],
		})
	end
end

function Wings.sweep(cast: Cast)
	local params = cast.Params
	cast:Startup()
	local feet = Fighters.feet(cast.Fighter)
	local count = if Wings.boardNear(feet.Position, params.BoardStuds) then params.PiecesByBoard else params.Pieces
	cast:Show("Sweep", { At = feet, Shakes = params.ShakesStuds })
	throwPieces(cast, count)
	if #cast:Sweep(cast.Move.Active) > 0 then
		cast:Say(cast.MoveId)
	end
	cast:Recover()
end

-- A piece passes whoever the wing or another piece has already hit.
function Wings.once(blow: FightTypes.Blow)
	local cast = blow.Cast
	if blow.Family ~= "Projectile" or not cast or cast.Began ~= blow.MoveId or not cast.Params.Piece then
		return
	end
	local before = cast.Landed[blow.Victim]
	if before and before ~= "Dodged" then
		blow.Outcome, blow.Damage, blow.Perfect = "Dodged", 0, false
	end
end

return Wings
