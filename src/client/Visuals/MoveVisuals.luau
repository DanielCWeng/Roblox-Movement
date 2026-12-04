--[[
	MoveVisuals: starts the client side of a move (animation, sounds, effects, and for your own character the
	movement itself). Behaviour per move lives in visual modules under src/client/Visuals that return:
	  { Kinds = { "Melee", ... } or Ids = { "Rook", ... }, onStart = function(ctx), onCancel = function(ctx) }
	ctx = { Model, Move, MoveId, Args, Start, ExtraStartup, IsOwn, Predicted }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CombatClock = require(Shared.CombatClock)

local AnimPlayer = require(script.Parent.Parent.Animation.AnimPlayer)

local MoveVisuals = {}

local FPS = Config.FPS
local byKind: { [string]: any } = {}
local byId: { [string]: any } = {}
local activeCtx: { [Model]: any } = {}

function MoveVisuals.register(mod: any)
	for _, k in mod.Kinds or {} do
		byKind[k] = mod
	end
	for _, id in mod.Ids or {} do
		byId[id] = mod
	end
end

local function handlerFor(move: any): any?
	return byId[move.Id] or byKind[move.Kind]
end

-- Which generated animation a move plays (side dashes and En Passant pick a left/right variant).
function MoveVisuals.animationName(move: any, args: any?): string
	local name = move.Animation
	local side = args and args.Side or 0
	if name == "DashSide" or name == "EnPassant" then
		return name .. (if side < 0 then "Left" else "Right")
	end
	return name
end

function MoveVisuals.totalSeconds(move: any, extra: number?): number
	return (move.Startup + move.Active + move.Recovery) / FPS + (extra or 0)
end

function MoveVisuals.start(ctx: any)
	local move = ctx.Move
	local model = ctx.Model
	MoveVisuals.cancel(model, true)
	activeCtx[model] = ctx
	local late = math.max(0, CombatClock.now() - (ctx.Start or CombatClock.now()))
	local animName = MoveVisuals.animationName(move, ctx.Args)
	if not ctx.NoDefaultAnimation then
		local startupSec = move.Startup / FPS
		ctx.Track = AnimPlayer.play(model, animName, {
			Length = (move.Startup + move.Active + move.Recovery) / FPS,
			Priority = AnimPlayer.Priority.Action,
			HoldAt = if (ctx.ExtraStartup or 0) > 0 then startupSec * 0.55 else nil,
			HoldFor = ctx.ExtraStartup or 0,
			StartAt = if not ctx.IsOwn and late > 0.05 then late else nil,
		})
	end
	local h = handlerFor(move)
	if h and h.onStart then
		h.onStart(ctx)
	end
end

function MoveVisuals.cancel(model: Model, replacing: boolean?)
	local ctx = activeCtx[model]
	if not ctx then
		return
	end
	activeCtx[model] = nil
	local h = handlerFor(ctx.Move)
	if h and h.onCancel then
		h.onCancel(ctx)
	end
	if not replacing then
		AnimPlayer.stopPriority(model, AnimPlayer.Priority.Action, 0.06)
	end
end

function MoveVisuals.current(model: Model): any?
	return activeCtx[model]
end

function MoveVisuals.init(folder: Instance)
	for _, d in folder:GetDescendants() do
		if d:IsA("ModuleScript") and d ~= script then
			local ok, mod = pcall(require, d)
			if ok and type(mod) == "table" and (mod.Kinds or mod.Ids) then
				MoveVisuals.register(mod)
				if type(mod.init) == "function" then
					mod.init()
				end
			elseif not ok then
				warn("[MoveVisuals] failed to load", d:GetFullName(), mod)
			end
		end
	end
end

return MoveVisuals
