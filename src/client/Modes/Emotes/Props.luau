--!strict
--[[
	Props: what one sees beside the body in the emotes that belong to nobody: a king to lay down, popcorn, a sign. Owner: MODES.
	Every function is an effect as in client/Moves/Cues: it runs on the body's own time and cleans up with the emote.
]]

local Build = require("../../Model/Build")
local ClientTypes = require("../../ClientTypes")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Fx = require("../../Fx/Fx")
local Hands = require("../../Moves/Hands")
local Paper = require("../../Fx/Paper")
local Pieces = require("../../Model/Pieces")
local Pool = require("../../Fx/Pool")
local Sounds = require("../../Sound/Sounds")

type Cue = ClientTypes.Cue

local COLORS = Config.Art.Colors
local IVORY, EBONY = Build.rgb(COLORS.Ivory), Build.rgb(COLORS.Ebony)
local MAPLE, WALNUT = Build.rgb(COLORS.Maple), Build.rgb(COLORS.Walnut)
local FLAG, BRASS = Build.rgb(COLORS.Flag), Build.rgb(COLORS.Brass)
local FOREVER = 60 * 600 -- frames; loops are ended by whoever does them

local Props = {}

local function put(model: Model, cue: Cue): Model
	model:PivotTo(Pool.Away)
	model.Parent = workspace:FindFirstChild("Effects")
	cue.Maid:Add(model)
	return model
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local function ahead(cue: Cue): CFrame
	local look = cue.At.LookVector
	return CFrame.lookAlong(Hands.feet(cue.Body), Vector3.new(look.X, 0, look.Z).Unit)
end

------------------------------------------------------------------------------------------------
-- Polite Clap
------------------------------------------------------------------------------------------------

function Props.clap(cue: Cue)
	for _, frames in { 20, 20, 20 } do
		cue:Wait(frames)
		Sounds.play("Blocked", Hands.between(cue.Body), { Volume = 0.35, Pitch = 1.5 })
	end
end

------------------------------------------------------------------------------------------------
-- I Resign
------------------------------------------------------------------------------------------------

local KING = 1.9 -- studs
local COMES, TIPS, LIES, LIFTED, STANDS = 18, 53, 64, 148, 162 -- frames, as in the pose

function Props.resign(cue: Cue)
	local king = put(Pieces.piece("King", KING, { Color = IVORY, Trim = BRASS }), cue)
	local foot = ahead(cue) * CFrame.new(0.45, 0, -2.25)
	local fell, stood = false, false
	cue.Maid:Add(Hands.draw(cue.Body, 200, function(frame)
		local there = smooth((frame - COMES) / 8) * smooth((198 - frame) / 8)
		if there <= 0 then
			king:PivotTo(Pool.Away)
			return
		end
		local over = if frame < LIFTED
			then math.clamp((frame - TIPS) / (LIES - TIPS), 0, 1) ^ 2.2
			else 1 - smooth((frame - LIFTED) / (STANDS - LIFTED))
		local bounce = if frame > LIES and frame < LIES + 9 then math.sin((frame - LIES) / 9 * math.pi) * 0.09 else 0
		local rim = KING * 0.2
		king:PivotTo(
			foot
				* CFrame.new(0, -KING * (1 - there), -rim)
				* CFrame.Angles(-(over - bounce) * math.pi / 2 * 0.97, 0, 0)
				* CFrame.new(0, 0, rim)
		)
		if frame >= LIES and not fell then
			fell = true
			Sounds.play("WoodFall", foot.Position, { Volume = 0.7, Pitch = 1.3 })
			Fx.dust(foot.Position + foot.LookVector * KING, 1.2)
		elseif frame >= STANDS and not stood then
			stood = true
			Sounds.play("BoardClack", foot.Position)
		end
	end))
	cue:Wait(200)
end

------------------------------------------------------------------------------------------------
-- Long Think
------------------------------------------------------------------------------------------------

local DOT_EVERY, DOTS = 40, 3

-- One dot, two dots, three dots. Then from the beginning.
function Props.think(cue: Cue)
	local dots: { BasePart } = {}
	for i = 1, DOTS do
		dots[i] = Pool.take("Ball", Vector3.one * 0.3, Pool.Away, { Color = IVORY })
	end
	cue.Maid:Add(function()
		for _, dot in dots do
			Pool.give(dot)
		end
	end)
	cue.Maid:Add(Hands.draw(cue.Body, FOREVER, function(frame)
		local head = Hands.limb(cue.Body, "Head")
		local at = CFrame.lookAlong(head.Position, cue.Body.Root.CFrame.LookVector) * CFrame.new(1.1, 1.5, 0)
		local inRound = frame % (DOT_EVERY * (DOTS + 1))
		for i, dot in dots do
			local since = inRound - i * DOT_EVERY * 0.8
			local size = smooth(since / 6) * smooth((DOT_EVERY * (DOTS + 1) - 6 - inRound) / 8)
			dot.Size = Vector3.one * (0.24 + 0.06 * i) * math.max(size, 0.02)
			dot.CFrame = if size > 0 then at * CFrame.new((i - 1) * 0.52, (i - 1) * 0.28, 0) else Pool.Away
		end
	end))
	cue:Wait(FOREVER)
end

------------------------------------------------------------------------------------------------
-- Draw?
------------------------------------------------------------------------------------------------

function Props.drawOffer(cue: Cue)
	local sign = Build.model("DrawOffer", {
		Build.part("Block", Vector3.new(2.7, 1.5, 0.12), CFrame.new(0, 0, 0.05), WALNUT),
		Build.part("Block", Vector3.new(2.5, 1.3, 0.14), CFrame.identity, IVORY, { Name = "Face" }),
		Build.part("Block", Vector3.new(0.16, 1.7, 0.16), CFrame.new(0, -1.4, 0.08), WALNUT),
	})
	local face = sign:FindFirstChild("Face") :: BasePart
	for _, side in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = side
		gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		gui.CanvasSize = Vector2.new(250, 130)
		gui.Parent = face
		local text = Instance.new("TextLabel")
		text.BackgroundTransparency = 1
		text.Position, text.Size = UDim2.fromScale(0.08, 0.1), UDim2.fromScale(0.84, 0.8)
		text.Text, text.TextScaled, text.TextColor3 = "DRAW?", true, EBONY
		text.FontFace = Font.new(Config.Art.Fonts.Display.Family)
		text.Parent = gui
	end
	put(sign, cue)
	Sounds.play("Press", cue.Body.Root)
	cue.Maid:Add(Hands.draw(cue.Body, FOREVER, function(frame)
		local up = smooth(frame / 12)
		local chest = Hands.limb(cue.Body, "UpperTorso")
		local at = CFrame.lookAlong(Hands.between(cue.Body), chest.CFrame.LookVector)
		sign:PivotTo(at * CFrame.new(0, 1.75 * up, -0.42) * CFrame.Angles(0, 0, 0.05 * math.sin(frame / 14)))
	end))
	cue:Wait(FOREVER)
end

------------------------------------------------------------------------------------------------
-- Popcorn
------------------------------------------------------------------------------------------------

local ROUND, BITES, STARTLED = 160, { 14, 62 }, 96 -- frames, as in the pose

function Props.spectator(cue: Cue)
	local parts = { Build.part("Block", Vector3.new(0.92, 1, 0.92), CFrame.new(0, 0.5, 0), IVORY) }
	for _, turn in { 0, 90 } do
		for _, x in { -0.28, 0.28 } do
			local at = CFrame.Angles(0, math.rad(turn), 0) * CFrame.new(x, 0.5, 0)
			table.insert(parts, Build.part("Block", Vector3.new(0.2, 1.01, 0.95), at, FLAG))
		end
	end
	for i = 1, 9 do
		local at = CFrame.new(((i - 1) % 3 - 1) * 0.27, 1.02 + (i * 7 % 3) * 0.07, ((i - 1) // 3 - 1) * 0.27)
		table.insert(parts, Build.part("Ball", Vector3.one * 0.34, at, Color3.fromRGB(250, 234, 180)))
	end
	local bucket = put(Build.model("Popcorn", parts), cue)
	local corn = Pool.take("Ball", Vector3.one * 0.26, Pool.Away, { Color = Color3.fromRGB(250, 234, 180) })
	cue.Maid:Add(function()
		Pool.give(corn)
	end)
	local round, isDone = 0, false
	cue.Maid:Add(Hands.draw(cue.Body, FOREVER, function(frame)
		local body = cue.Body
		local at = CFrame.lookAlong(Hands.at(body, "Left"), body.Root.CFrame.LookVector) * CFrame.new(0.3, 0, -0.45)
		bucket:PivotTo(at)
		local now = frame % ROUND
		if frame // ROUND > round then
			round, isDone = frame // ROUND, false
		end
		local holds = false
		for _, bite in BITES do
			holds = holds or (now > bite - 12 and now < bite + 4)
		end
		corn.CFrame = if holds then CFrame.new(Hands.at(body, "Right") + Vector3.new(0, 0.3, 0)) else Pool.Away
		if now >= STARTLED and not isDone then -- something happened over there
			isDone = true
			for i = 1, 6 do
				Paper.throw({
					At = (at * CFrame.new(0, 1.2, 0)).Position,
					Velocity = Vector3.new(math.sin(i * 2.1) * 4, 13 + i, math.cos(i * 2.1) * 4),
					Size = Vector3.one * 0.22,
					Color = Color3.fromRGB(250, 234, 180),
					Rest = 1,
				})
			end
		end
	end))
	cue:Wait(FOREVER)
end

------------------------------------------------------------------------------------------------
-- Just a Pawn
------------------------------------------------------------------------------------------------

local TALL = 4.9

function Props.statue(cue: Cue)
	local body = cue.Body
	local pawn = put(Pieces.piece("Pawn", TALL, { Color = MAPLE, Trim = Build.rgb(body.Character.Colors.Main) }), cue)
	local hidden: { Instance } = {}
	for _, item in body.Model:GetDescendants() do
		if (item:IsA("BasePart") or item:IsA("Decal")) and (item :: any).Transparency < 1 then
			table.insert(hidden, item)
		end
	end
	local function show(on: boolean)
		for _, item: any in hidden do
			item.LocalTransparencyModifier = if on then 0 else 1
		end
	end
	local function puff()
		Fx.squares(CFrame.lookAlong(body.Root.Position, Vector3.yAxis), 8, 9, MAPLE)
		Sounds.play("BoardClack", body.Root, { Pitch = 0.8 })
	end
	cue.Maid:Add(function()
		show(true)
		puff()
	end)
	puff()
	cue.Maid:Add(Hands.draw(body, FOREVER, function(frame)
		show(false) -- every frame: the camera shows one's own body again when it moves
		local rocks = math.exp(-frame / 9) * math.sin(frame * 0.55) * 0.12
		pawn:PivotTo(ahead(cue) * CFrame.Angles(0, 0, rocks))
	end))
	cue:Wait(FOREVER)
end

------------------------------------------------------------------------------------------------
-- Caro-Can-Can
------------------------------------------------------------------------------------------------

local BEAT, SQUARE = 16, 2 -- frames, studs

-- A floor of two colours that changes with every beat.
function Props.canCan(cue: Cue)
	local tiles: { BasePart } = {}
	for i = 1, 8 do
		tiles[i] = Pool.take("Block", Vector3.new(SQUARE - 0.08, 0.1, SQUARE - 0.08), Pool.Away, { Color = IVORY })
	end
	cue.Maid:Add(function()
		for _, tile in tiles do
			Pool.give(tile)
		end
	end)
	local main = Build.rgb(cue.Body.Character.Colors.Main)
	local at, beat = ahead(cue), -1
	cue.Maid:Add(Hands.draw(cue.Body, FOREVER, function(frame)
		local comes = smooth(frame / 12)
		if frame // BEAT > beat then
			beat = frame // BEAT
			for i, tile in tiles do
				tile.Color = if (i + (i - 1) // 4 + beat) % 2 == 0 then IVORY else main
			end
			if beat % 2 == 1 then
				Sounds.play("BoardClack", at.Position, { Volume = 0.45, Pitch = if beat % 4 == 1 then 1.2 else 1 })
			end
		end
		for i, tile in tiles do
			local column, row = (i - 1) % 4, (i - 1) // 4
			tile.CFrame = at * CFrame.new((column - 1.5) * SQUARE, 0.08 * comes - 0.07, (0.5 - row) * SQUARE)
		end
	end))
	cue:Wait(FOREVER)
end

------------------------------------------------------------------------------------------------
-- Curtain Call
------------------------------------------------------------------------------------------------

function Props.curtainCall(cue: Cue)
	for _, frames in { 58, 70 } do
		cue:Wait(frames)
		for side = -1, 1, 2 do
			local at = (cue.Body.Root.CFrame * CFrame.new(side * 1.4, 4, -1.5)).Position
			Fx.squares(CFrame.lookAlong(at, Vector3.yAxis), 6, 8, if side < 0 then FLAG else BRASS)
		end
	end
end

return Props
