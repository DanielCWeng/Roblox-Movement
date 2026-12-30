--!strict
-- The pawn that the Training Dummy throws. Owner: CORE_KIT.

local ClientTypes = require("../../ClientTypes")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Pieces = require("../../Model/Pieces")
local Pool = require("../../Fx/Pool")
local Sounds = require("../../Sound/Sounds")

type Cue = ClientTypes.Cue

local MAPLE, FELT = Color3.fromRGB(224, 190, 140), Color3.fromRGB(47, 93, 80)
local LEAVES = 25 -- frame
local TURNS = 9 -- radians a second, end over end

local function pawn(cue: Cue): Model
	local model = Pieces.piece("Pawn", 2.1, { Color = MAPLE, Trim = FELT })
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(model)
	return model
end

return {
	PawnToss = function(cue: Cue)
		local model = pawn(cue)
		cue.Maid:Add(Hands.draw(cue.Body, LEAVES, function()
			model:PivotTo(CFrame.new(Hands.at(cue.Body, "Right") - Vector3.yAxis))
		end))
		cue:Wait(LEAVES)
		model:PivotTo(Pool.Away)
	end,
	PawnTossShot = function(cue: Cue)
		local model = pawn(cue)
		local turned = 0
		Sounds.play("Swing", cue.At.Position)
		cue.Data.Each(function(at: CFrame, dt: number)
			turned += dt * TURNS
			model:PivotTo(at * CFrame.Angles(-turned, 0, 0) * CFrame.new(0, -1.05, 0))
		end)
	end,
	PawnTossShotEnd = function(cue: Cue)
		Sounds.play("WoodBreak", cue.At.Position)
		Fx.debris(cue.At.Position, 6, 18, MAPLE)
		Fx.dust(cue.At.Position, 3)
	end,
}
