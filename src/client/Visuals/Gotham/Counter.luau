--[[
	Counter-Gambit visuals (Gotham move 4). The stance plays from the move data (an open, inviting guard) with a gold
	glint while the window is open. When a hit is countered, the short "CounterStrike" cutscene (no camera move)
	plays the strike: Gotham hits back on the "Strike" shot, the enemy is knocked away when it ends.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)
local Vec = require(Shared.Util.Vec)

local Client = script.Parent.Parent.Parent
local Fighters = require(Client.Fighters)
local AnimPlayer = require(Client.Animation.AnimPlayer)
local Impact = require(Client.Effects.Impact)
local Shake = require(Client.Effects.Shake)
local CutscenePlayer = require(Client.Cutscene.CutscenePlayer)
local MoveVisuals = require(script.Parent.Parent.MoveVisuals)

local Counter = { Ids = { "Counter" } }

local GOLD = Vec.color(Config.Awakening.AuraColor)
local C = Config.Characters.Gotham.Counter

-- A gold outline while the counter window is open.
function Counter.onStart(ctx: any)
	local model = ctx.Model
	local h = Instance.new("Highlight")
	h.Name = "CounterGlint"
	h.FillTransparency = 1
	h.OutlineColor = GOLD
	h.OutlineTransparency = 1
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Adornee = model
	h.Parent = model
	ctx.Glint = h
	local from = C.StartupFrames / Config.FPS
	local to = (C.StartupFrames + C.WindowFrames) / Config.FPS
	CombatClock.delay(from, function()
		if MoveVisuals.current(model) == ctx and h.Parent then
			h.OutlineTransparency = 0.1
		end
	end)
	CombatClock.delay(to, function()
		if h.Parent then
			TweenService:Create(h, TweenInfo.new(0.12), { OutlineTransparency = 1 }):Play()
			task.delay(0.15, function()
				h:Destroy()
			end)
		end
	end)
end

function Counter.onCancel(ctx: any)
	if ctx.Glint then
		ctx.Glint:Destroy()
	end
end

function Counter.init()
	CutscenePlayer.register("CounterStrike", {}, {
		onStart = function(cs)
			local g, enemy = cs.Data.Caster, cs.Data.Enemy
			if g then
				MoveVisuals.cancel(g, true)
				AnimPlayer.play(g, "CounterStrike", { Priority = AnimPlayer.Priority.Reaction })
			end
			if enemy then
				MoveVisuals.cancel(enemy)
				AnimPlayer.play(enemy, "Hitstun", { Priority = AnimPlayer.Priority.Reaction, Length = cs.Duration })
			end
		end,
		onShot = function(cs, shot)
			if shot == "Strike" then
				local root = Fighters.root(cs.Data.Enemy)
				if root then
					Impact.sparks(root.Position, true, GOLD)
				end
				if Fighters.isMe(cs.Data.Caster) or Fighters.isMe(cs.Data.Enemy) then
					Shake.add("Medium")
					Impact.fovPunch(Config.Camera.FovPunchDegrees * 0.5)
				end
			end
		end,
	})
end

return Counter
