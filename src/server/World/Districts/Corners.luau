--!strict
-- Corners: what stands at the corners of the houses, and nowhere else on the ground: the four rooks that look in at the
-- Board, and the pawns one can throw (ThrowSystem).

local Bench = require("@game/ReplicatedStorage/Shared/MapKit/Bench")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Standing = require("../Standing")

type Bench = Bench.Bench

local ROOKS, PAWNS = Config.Place.CornerRooks, Config.Place.Throwables
local LEAN = 9 -- degrees the crooked one leans to the south

-- SecretSystem finds them by their tag.
local function rooks(bench: Bench)
	for i, at in ROOKS.At do
		local crooked = i == ROOKS.Crooked
		local toBoard = math.deg(math.atan2(at[1], at[2]))
		local own = bench
			:at(at[1], 0, at[2], if crooked then 20 else toBoard)
			:breakable({ Id = `CornerRook{i}`, Strength = 2, Look = "Wood" })
		Standing.piece(own, "Rook", ROOKS.Height, CFrame.identity, if i % 2 == 0 then "Ebony" else "Ivory")
		own.Folder:AddTag("CornerRook")
		own.Folder:SetAttribute("Crooked", crooked)
		if crooked then
			local model = own.Folder :: Model
			model:PivotTo(CFrame.Angles(math.rad(LEAN), 0, 0) + model:GetPivot().Position)
		end
	end
end

local function pawns(bench: Bench)
	for i, at in PAWNS.At do
		local own = bench:at(at[1], at[3] or 0, at[2]):model(`Throwable{i}`)
		Standing.piece(own, "Pawn", PAWNS.Height, CFrame.identity, if i % 2 == 0 then "Ivory" else "Ebony")
		own.Folder:AddTag("Throwable")
		own.Folder:SetAttribute("White", i % 2 == 0)
	end
end

return function(folder: Instance, at: CFrame)
	local bench = Bench.new(folder, at, Config.Place.Seed)
	rooks(bench)
	pawns(bench)
end
