--!strict
-- One Bright Year, shot by shot: a row of pieces that gets shorter, a man who finds that funny, and a cape on fire.

local Air = require("../../../Scenes/Air")
local ClientTypes = require("../../../ClientTypes")
local Costume = require("../Costume")
local Fx = require("../../../Fx/Fx")
local Impacts = require("./Impacts")
local Look = require("../Look")
local Props = require("./Props")

type Stage = ClientTypes.Stage

------------------------------------------------------------------------------------------------
-- One piece left
------------------------------------------------------------------------------------------------

local ROW: { { Kind: string, X: number, Tall: number, Gone: number } } = { -- Gone: share of the shot
	{ Kind = "Rook", X = -4.4, Tall = 2.5, Gone = 0.16 },
	{ Kind = "Knight", X = -2.2, Tall = 2.7, Gone = 0.3 },
	{ Kind = "Bishop", X = 2.2, Tall = 3, Gone = 0.43 },
	{ Kind = "Queen", X = 4.4, Tall = 3.5, Gone = 0.55 },
}

local function onePieceLeft(stage: Stage)
	stage:Sound("ScenePiece")
	if not stage.Close then
		return
	end
	stage:World("Show")
	Props.alone(stage)
	for _, plan in ROW do
		local at, x, tall = plan.Gone * stage.Seconds, plan.X, plan.Tall
		local home = CFrame.new(x, 0, -4 - math.abs(x) * 0.25)
		local model = Props.piece(stage, plan.Kind, tall)
		stage:Each(function(t)
			model:PivotTo(stage.Origin * (if t < at then home * CFrame.Angles(0, 1.1, 0) else Props.AWAY))
		end)
		stage:Sound("Gone", at)
		stage:Once(at, function()
			Look.puff((stage.Origin * home).Position + Vector3.new(0, tall * 0.5, 0), tall * 0.75)
		end)
	end
	local pawn = Props.piece(stage, "Pawn", 2.1)
	local lit = Props.piece(stage, "Pawn", 2.1, true)
	local burns = 0.8 * stage.Seconds
	stage:Sound("Snap", burns)
	stage:Each(function(t)
		local place = stage.Origin * CFrame.new(0, 0, -4)
		pawn:PivotTo(if t < burns then place else stage.Origin * Props.AWAY)
		lit:PivotTo(if t >= burns then place else stage.Origin * Props.AWAY)
	end)
	stage:Once(burns, function()
		Look.glint((stage.Origin * CFrame.new(0, 1.8, -3.4)).Position, 2.2, 0.3)
	end)
	Props.embers(stage, Vector3.new(0, 3, -4), Vector3.new(0, 1.5, 0), burns, 20)
end

------------------------------------------------------------------------------------------------
-- He laughs
------------------------------------------------------------------------------------------------

local function heLaughs(stage: Stage)
	stage:Pose(1, "Laughs", { Fade = 0 })
	stage:Sound("SceneLaugh", 0.22)
	stage:Rim(1, Look.Ember, { Side = 1 })
	stage:Focus(4, 3, 0.5)
	Props.cape(stage)
	if stage.Close then
		stage:World("Show")
		Props.embers(stage, Vector3.new(0, 4, 1), Vector3.new(0, 1.6, 0))
	end
end

------------------------------------------------------------------------------------------------
-- One bright year. Frames of the pose Blazes: his arms fly open on 26
------------------------------------------------------------------------------------------------

local BURNS = 26 / 60
local TONGUES = 14

-- Flames that stand round him for a moment: long squares, on their points.
local function flames(stage: Stage)
	for i = 1, TONGUES do
		local color = if i % 3 == 0 then Look.Paper elseif i % 3 == 1 then Look.Ember else Look.Coal
		local part = Props.glow(stage, "Block", color)
		-- All round him but not before the lens.
		local turn, late = math.rad(50 + 260 * i / TONGUES), (i * 0.37) % 0.14
		stage:Each(function(t)
			local since = t - BURNS - late
			local up = Props.out(since / 0.16) * (1 - Props.smooth((since - 0.25) / 0.5))
			if up <= 0.02 then
				part.CFrame = stage.Origin * Props.AWAY
				return
			end
			local side = (0.6 + i % 3 * 0.25) * up
			part.Size = Vector3.new(side, side * 3, 0.12)
			part.CFrame = stage.Origin
				* CFrame.Angles(0, turn, 0)
				* CFrame.new(0, side * 1.4 + 1.5 * since, -2.6 - since * 2)
				* CFrame.Angles(-0.25, 0, math.sin(t * 22 + i) * 0.12)
		end)
	end
end

local function oneBrightYear(stage: Stage)
	stage:Impact(BURNS, Impacts.blow({ Of = 1, Part = "UpperTorso" }, 90))
	stage:Strike(1, "Blazes", BURNS, { Fade = 0 })
	stage:Sound("SceneCloth", BURNS - 0.16)
	stage:Sound("SceneBurns", BURNS)
	stage:Shake(BURNS, Vector3.new(0, 0.35, 0), 0.4, 3)
	Air.shock(stage, BURNS, Vector3.new(0, 0.3, 0), 20, Look.Ember, 0.4)
	Air.dust(stage, BURNS, Vector3.zero, 6, { Count = 14, Size = 0.7 })
	flames(stage)
	stage:Once(BURNS, function()
		Fx.squares(CFrame.lookAlong(stage.Origin.Position + Vector3.new(0, 2, 0), Vector3.yAxis), 14, 18, Look.Ember)
	end)
	local own = stage.Cast[1]
	if not (stage.Close and own) then
		return
	end
	stage:World("Show")
	Costume.Calm(own)
	Props.cape(stage, function(t)
		return Props.out((t - BURNS + 0.04) / 0.12)
	end, function(t)
		return Vector3.new(0, 26 * Props.smooth((t - BURNS) / 0.2), 0) -- the heat lifts it
	end)
	stage:Rim(1, Look.Ember, { Side = 1, Width = 0.1, At = BURNS })
	Props.embers(stage, Vector3.new(0, 5, 0), Vector3.new(0, 7, 0), BURNS, 46)
	local awake = false
	stage:Each(function(t)
		if t >= BURNS and not awake then
			awake = true
			Costume.Awaken(own)
		end
	end)
end

return { ["One piece left"] = onePieceLeft, ["He laughs"] = heLaughs, ["One bright year"] = oneBrightYear }
