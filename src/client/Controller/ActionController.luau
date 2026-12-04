--[[
	ActionController: your inputs. Sends every action to the server (which decides) and, when the local mirror
	of the rules says it will be accepted, starts the animation/movement immediately so it feels instant.
	The server's MoveStart either confirms the prediction or corrects it; a rejection cancels it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local CombatClock = require(Shared.CombatClock)
local Characters = require(Shared.Characters)
local ComboChain = require(Shared.Core.ComboChain)
local DashRules = require(Shared.Core.DashRules)
local M1Variant = require(Shared.Core.M1Variant)
local MoveTimeline = require(Shared.Core.MoveTimeline)
local Takeback = require(Shared.Core.Takeback)

local Client = script.Parent.Parent
local ClientBus = require(Client.ClientBus)
local Fighters = require(Client.Fighters)
local AnimPlayer = require(Client.Animation.AnimPlayer)
local MoveVisuals = require(Client.Visuals.MoveVisuals)

local ActionController = {}

local FPS = Config.FPS
local PREDICTION_MATCH_SECONDS = 0.5

local combo = ComboChain.new()
local dash = DashRules.new()
local readyAt: { [string]: number } = {} -- server cooldown snapshot
local busyUntil = -math.huge
local predicted: { moveId: string, at: number, confirmed: boolean }? = nil
local current: { move: any, timeline: any }? = nil -- your own move in progress (predicted or confirmed)

ActionController.readyAt = readyAt
-- Called with short feedback text ("Touch-move!", "Can't escape: ..."). Set by the client's effects module.
ActionController.onToast = nil :: ((string) -> ())?

local function toast(text: string)
	if ActionController.onToast then
		ActionController.onToast(text)
	end
end

local function me(): Model?
	return Fighters.me()
end

local function characterDef(): any?
	local m = me()
	local id = m and m:GetAttribute("CharacterId")
	if type(id) ~= "string" then
		return nil
	end
	return Characters.get(id)
end

local function free(now: number): boolean
	local m = me()
	if not m then
		return false
	end
	if (m:GetAttribute("Stunned") or "") ~= "" or m:GetAttribute("Locked") or m:GetAttribute("Ragdolled") then
		return false
	end
	return now >= busyUntil
end

local function cooldownReady(key: string?, now: number): boolean
	if not key then
		return true
	end
	local t = readyAt[key]
	return t == nil or now >= t
end

local function send(action: { [string]: any })
	Net.get("Action"):FireServer(action)
end

-- Camera-relative movement input: forward (+W/-S), right (+D/-A), and the world direction it points.
function ActionController.moveInput(): (number, number, Vector3)
	local f, r = 0, 0
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then
		f += 1
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		f -= 1
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then
		r += 1
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		r -= 1
	end
	local cam = workspace.CurrentCamera
	local look = if cam then cam.CFrame.LookVector else Vector3.new(0, 0, -1)
	local flatLook = Vector3.new(look.X, 0, look.Z)
	flatLook = if flatLook.Magnitude > 1e-3 then flatLook.Unit else Vector3.new(0, 0, -1)
	local right = flatLook:Cross(Vector3.yAxis)
	local dir = flatLook * f + right * r
	if dir.Magnitude < 1e-3 then
		dir = flatLook
	end
	return f, r, dir.Unit
end

-- Your own air state, the same rule the server uses (Core/M1Variant).
local function airState(): M1Variant.AirState
	local m = me()
	local root = Fighters.root(m)
	local hum = Fighters.humanoid(m)
	if not m or not root or not hum then
		return "Ground"
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { m }
	local toFeet = root.Size.Y / 2 + hum.HipHeight
	local result = workspace:Raycast(root.Position, Vector3.new(0, -(toFeet + 60), 0), params)
	local floorDistance = if result then math.max(0, (root.Position.Y - toFeet) - result.Position.Y) else math.huge
	return M1Variant.airState(floorDistance, root.AssemblyLinearVelocity.Y, Config.M1.Air)
end

local function predictStart(move: any, args: any, now: number)
	local m = me()
	if not m then
		return
	end
	predicted = { moveId = move.Id, at = now, confirmed = false }
	current = { move = move, timeline = MoveTimeline.new(now, move.Startup, move.Active, move.Recovery, FPS) }
	busyUntil = now + MoveVisuals.totalSeconds(move)
	MoveVisuals.start({
		Model = m,
		Move = move,
		MoveId = move.Id,
		Args = args,
		Start = now,
		ExtraStartup = 0,
		IsOwn = true,
		Predicted = true,
	})
end

function ActionController.m1()
	local def = characterDef()
	local m = me()
	if not def or not m then
		return
	end
	local now = CombatClock.now()
	send({ Type = "M1" })
	if m:GetAttribute("Blocking") or not free(now) or ComboChain.isLocked(combo, now) then
		return
	end
	local index = ComboChain.nextIndex(combo, now, Config.M1)
	local move = def.Moves[M1Variant.moveId(index, #Config.M1.Hits, airState())] or def.Moves["M1_" .. index]
	if not move then
		return
	end
	ComboChain.onSwingStart(combo, index, now, MoveVisuals.totalSeconds(move), Config.M1, FPS)
	CombatClock.delay((move.Startup + move.Active) / FPS, function()
		ComboChain.onActiveEnd(combo, CombatClock.now(), Config.M1, FPS)
	end)
	predictStart(move, {}, now)
end

function ActionController.dash()
	local def = characterDef()
	if not def then
		return
	end
	local now = CombatClock.now()
	local f, r, dir = ActionController.moveInput()
	send({ Type = "Dash", Forward = f, Right = r, Dir = dir })
	local dashType, side = DashRules.classify(f, r, Config.Dash)
	if not free(now) or not (DashRules.canDash(dash, dashType, now)) then
		return
	end
	-- Server snapshot wins over the local mirror if they disagree.
	if not cooldownReady("Dash" .. dashType, now) then
		return
	end
	DashRules.commit(dash, dashType, now, Config.Dash, FPS)
	local move = def.Moves["Dash_" .. dashType]
	if move then
		predictStart(move, { DashType = dashType, Side = side, Dir = dir }, now)
	end
end

function ActionController.block(down: boolean)
	send({ Type = "Block", Down = down })
	local m = me()
	if m and down and free(CombatClock.now()) then
		AnimPlayer.play(m, "Block", { Priority = AnimPlayer.Priority.Block, Looped = true })
	elseif m and not down then
		AnimPlayer.stop(m, "Block")
	end
end

function ActionController.skill(slot: string)
	local def = characterDef()
	if not def then
		return
	end
	local now = CombatClock.now()
	local f, r, dir = ActionController.moveInput()
	send({ Type = "Skill", Slot = slot, Forward = f, Right = r, Dir = dir })
	local moveId = def.Slots[slot]
	local move = moveId and def.Moves[moveId]
	if not move or not free(now) or not cooldownReady(move.CooldownKey, now) then
		return
	end
	if move.Predict == false then
		return
	end
	predictStart(move, { Side = if r < 0 then -1 else 1, Right = r, Forward = f, Dir = dir }, now)
end

-- R: the special (Gotham: Takeback). Predicted when the local mirror says it'll work, so it feels instant.
function ActionController.special()
	local def = characterDef()
	local m = me()
	if not def or not m then
		return
	end
	local now = CombatClock.now()
	send({ Type = "Special" })
	if def.Special ~= "Takeback" or not current or now >= busyUntil then
		return
	end
	local mv = current.move
	local info = {
		Category = mv.Category,
		Startup = mv.Startup,
		IsDash = mv.IsDash == true,
		CooldownKey = mv.CooldownKey,
		ComboIndex = mv.Params and mv.Params.ComboIndex,
	}
	local ok = Takeback.check({
		move = info,
		phase = MoveTimeline.phase(current.timeline, now),
		takebackReady = cooldownReady("Takeback", now),
	})
	if ok then
		if info.ComboIndex then
			ComboChain.takeBack(combo, info.ComboIndex, now, Config.M1, FPS)
		end
		busyUntil = -math.huge
		predicted = nil
		current = nil
		MoveVisuals.cancel(m)
	end
end

-- G: awaken at "M1"; while awakened, open the domain. The server decides (no prediction).
function ActionController.awaken()
	local _, _, dir = ActionController.moveInput()
	send({ Type = "Awakening", Dir = dir })
end

function ActionController.isBusy(): boolean
	return not free(CombatClock.now())
end

local function onMoveStart(e: any)
	local model = e.Model
	if not model then
		return
	end
	local def = Characters.get(e.CharacterId)
	local move = def and def.Moves[e.MoveId]
	if not move then
		return
	end
	if Fighters.isMe(model) then
		local now = CombatClock.now()
		busyUntil = e.Start + MoveVisuals.totalSeconds(move, e.ExtraStartup)
		current = {
			move = move,
			timeline = MoveTimeline.new(e.Start, move.Startup, move.Active, move.Recovery, FPS, e.ExtraStartup or 0),
		}
		if predicted and not predicted.confirmed and predicted.moveId == e.MoveId and now - predicted.at < PREDICTION_MATCH_SECONDS then
			predicted.confirmed = true
			-- Use the server's args (e.g. targets) for anything the prediction didn't know.
			local ctx = MoveVisuals.current(model)
			if ctx then
				ctx.ServerArgs = e.Args
				ctx.InstId = e.InstId
			end
			return
		end
		predicted = nil
	end
	MoveVisuals.start({
		Model = model,
		Move = move,
		MoveId = e.MoveId,
		Args = e.Args or {},
		ServerArgs = e.Args,
		Start = e.Start,
		ExtraStartup = e.ExtraStartup or 0,
		IsOwn = Fighters.isMe(model),
		Predicted = false,
		InstId = e.InstId,
	})
end

function ActionController.init()
	ClientBus.on("MoveStart", onMoveStart)
	ClientBus.on("Rejected", function(e)
		local m = me()
		if not m then
			return
		end
		if e.Reason == "TouchMove" and (e.Action == "Skill" or e.Action == "Dash" or e.Action == "Awakening") then
			toast("Touch-move: that move is committed (R = Takeback)")
		elseif e.Reason == "Zugzwang" then
			toast("Zugzwang: you can't block. Act!")
		end
		if e.Action == "Block" then
			AnimPlayer.stop(m, "Block")
			return
		end
		if predicted and not predicted.confirmed then
			predicted = nil
			busyUntil = -math.huge
			MoveVisuals.cancel(m)
			if e.Action == "M1" then
				ComboChain.reset(combo)
			end
		end
	end)
	ClientBus.on("Cooldowns", function(e)
		table.clear(readyAt)
		for k, v in e.ReadyAt do
			readyAt[k] = v
		end
		-- Keep the local dash mirror in line with the server.
		for _, t in { "Side", "Back", "Front" } do
			local v = e.ReadyAt["Dash" .. t]
			if v then
				dash.readyAt[t] = v
			end
		end
	end)
	ClientBus.on("MoveCancel", function(e)
		if Fighters.isMe(e.Model) then
			busyUntil = -math.huge
			predicted = nil
			current = nil
		end
	end)
	ClientBus.on("EscapeRefused", function(e)
		local why = {
			Unescapable = "Can't escape: this knockdown is unescapable",
			NoTime = "Can't escape: not enough time on your clock",
			TooEarly = "Too early to escape",
		}
		local text = why[e.Reason]
		if text then
			toast(text)
		end
	end)
	ClientBus.on("Reset", function()
		ComboChain.reset(combo)
		DashRules.reset(dash)
		table.clear(readyAt)
		busyUntil = -math.huge
		predicted = nil
		current = nil
	end)
end

return ActionController
