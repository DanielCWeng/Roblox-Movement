--[[
	En Passant visuals: the diagonal sidestep (your client moves your character), and the capture cutscene:
	camera snaps to the side in slow-mo, a ghost pawn strikes the enemy from behind, "HOLY HELL".
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Motion = require(Shared.Util.Motion)

local Client = script.Parent.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Fighters = require(Client.Fighters)
local Sound = require(Client.Effects.Sound)
local Impact = require(Client.Effects.Impact)
local Afterimage = require(Client.Effects.Afterimage)
local CutscenePlayer = require(Client.Cutscene.CutscenePlayer)
local HUD = require(Client.UI.HUD)
local Pieces = require(script.Parent.Pieces)

local EnPassant = { Ids = { "EnPassant" } }

local FPS = Config.FPS
local GHOST = Color3.fromRGB(235, 240, 255)
local CAM_SIDE_DISTANCE = 13
local CAM_HEIGHT = 4

function EnPassant.onStart(ctx: any)
	local move = ctx.Move
	Sound.play("DashWhoosh", ctx.Model, { PitchScale = 0.8 })
	if ctx.Predicted and move.IFrames then
		Afterimage.window(ctx.Model, ctx.Start + (move.IFrames.From - 1) / FPS, ctx.Start + move.IFrames.To / FPS)
	end
	if not ctx.IsOwn then
		return
	end
	local root = Fighters.root(ctx.Model)
	local hum = Fighters.humanoid(ctx.Model)
	if not root or not hum then
		return
	end
	local look = root.CFrame.LookVector
	local facing = Vector3.new(look.X, 0, look.Z).Unit
	local side = if (ctx.Args and ctx.Args.Side or 1) < 0 then -1 else 1
	local dir = (facing + facing:Cross(Vector3.yAxis) * side).Unit
	hum.AutoRotate = false
	Motion.dash(root, dir, move.Params.Distance, CombatClock.toReal(move.Active / FPS))
	CombatClock.delay((move.Startup + move.Active + move.Recovery) / FPS, function()
		if hum.Parent then
			hum.AutoRotate = true
		end
	end)
end

function EnPassant.onCancel(ctx: any)
	if ctx.IsOwn then
		local root = Fighters.root(ctx.Model)
		if root then
			Motion.stop(root)
		end
		local hum = Fighters.humanoid(ctx.Model)
		if hum then
			hum.AutoRotate = true
		end
	end
end

local function sideCamera(ctx: any, pushIn: number): CFrame?
	local g = Fighters.root(ctx.Data.Gotham)
	local e = Fighters.root(ctx.Data.Enemy)
	if not g or not e then
		return nil
	end
	local mid = (g.Position + e.Position) / 2
	local line = Vector3.new(e.Position.X - g.Position.X, 0, e.Position.Z - g.Position.Z)
	if line.Magnitude < 1e-3 then
		line = Vector3.new(0, 0, -1)
	end
	local perp = line.Unit:Cross(Vector3.yAxis)
	local dist = CAM_SIDE_DISTANCE - pushIn
	return CFrame.lookAt(mid + perp * dist + Vector3.new(0, CAM_HEIGHT, 0), mid + Vector3.new(0, 1.5, 0))
end

local function ghostPawnStrike(ctx: any)
	local enemy = Fighters.root(ctx.Data.Enemy)
	if not enemy then
		return
	end
	local behind: Vector3 = ctx.Data.Behind or (enemy.Position - enemy.CFrame.LookVector * 3)
	local pawn = Pieces.pawn(1.4, GHOST, Enum.Material.Neon, 0.35)
	pawn.Parent = Impact.folder()
	local ground = Vector3.new(behind.X, enemy.Position.Y - 2.5, behind.Z)
	local start = CFrame.lookAt(ground - (enemy.Position - behind).Unit * 3, Vector3.new(enemy.Position.X, ground.Y, enemy.Position.Z))
	pawn:PivotTo(start)
	local strikeSeconds = CombatClock.toReal(0.15)
	local value = Instance.new("CFrameValue")
	value.Value = start
	value.Changed:Connect(function(cf)
		pawn:PivotTo(cf)
	end)
	local target = CFrame.lookAt(Vector3.new(enemy.Position.X, ground.Y, enemy.Position.Z) - (enemy.Position - behind).Unit * 0.5, Vector3.new(enemy.Position.X, ground.Y, enemy.Position.Z))
	TweenService:Create(value, TweenInfo.new(strikeSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Value = target }):Play()
	task.delay(strikeSeconds, function()
		Impact.sparks(enemy.Position, true, GHOST)
		Pieces.fadeOut(pawn, 0.35)
		value:Destroy()
	end)
end

local holyGui: ScreenGui? = nil

local function holyHellPop(isParticipant: boolean, gotham: Model?)
	-- Everyone sees it above Gotham; participants also get a big screen pop.
	local head = Fighters.head(gotham)
	if head then
		local bb = Instance.new("BillboardGui")
		bb.Adornee = head
		bb.AlwaysOnTop = true
		bb.Size = UDim2.fromOffset(260, 70)
		bb.StudsOffsetWorldSpace = Vector3.new(0, 4.5, 0)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromScale(1, 1)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.GothamBlack
		l.TextScaled = true
		l.Text = "HOLY HELL"
		l.TextColor3 = Color3.fromRGB(255, 215, 90)
		l.TextStrokeTransparency = 0
		l.Parent = bb
		bb.Parent = head
		task.delay(1.2, function()
			bb:Destroy()
		end)
	end
	if isParticipant then
		local gui = holyGui
		if not gui then
			local g = Instance.new("ScreenGui")
			g.Name = "HolyHell"
			g.IgnoreGuiInset = true
			g.ResetOnSpawn = false
			g.DisplayOrder = 60
			g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
			holyGui = g
			gui = g
		end
		local l = Instance.new("TextLabel")
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.fromScale(0.5, 0.42)
		l.Size = UDim2.fromScale(0.2, 0.08)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.GothamBlack
		l.TextScaled = true
		l.Text = "HOLY HELL"
		l.Rotation = -6
		l.TextColor3 = Color3.fromRGB(255, 215, 90)
		l.TextStrokeTransparency = 0
		l.Parent = gui
		TweenService:Create(l, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromScale(0.6, 0.2) }):Play()
		task.delay(0.8, function()
			TweenService:Create(l, TweenInfo.new(0.3), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end)
		task.delay(1.2, function()
			l:Destroy()
		end)
	end
end

function EnPassant.init()
	CutscenePlayer.register("EnPassantCapture", {
		SnapSide = function(ctx, _alpha)
			return sideCamera(ctx, 0), 60
		end,
		GhostStrike = function(ctx, alpha)
			return sideCamera(ctx, alpha * 2), 58
		end,
		HolyHell = function(ctx, alpha)
			local g = Fighters.head(ctx.Data.Gotham)
			if not g then
				return nil
			end
			local face = g.CFrame.LookVector
			local d = 7 - alpha * 1.5
			return CFrame.lookAt(g.Position + face * d + Vector3.new(0, 0.5, 0), g.Position), 55
		end,
	}, {
		onShot = function(ctx, shot)
			if shot == "GhostStrike" then
				ghostPawnStrike(ctx)
			end
		end,
	})
	ClientBus.on("HolyHell", function(e)
		local cur = CutscenePlayer.current()
		holyHellPop(cur ~= nil and cur.ownsCamera and cur.Id == "EnPassantCapture", e.Gotham)
	end)
	ClientBus.on("Capture", function(e)
		HUD.setCaptures(e.Count)
	end)
end

return EnPassant
