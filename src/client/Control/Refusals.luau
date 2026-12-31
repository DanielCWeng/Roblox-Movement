--!strict
--[[
	Refusals: why a press can do nothing now, and how soon that may change, by the same rules as the server. If it changes
	within the buffer the press waits for it; otherwise the player hears the reason at once (Predict).
]]

local Characters = require("@game/ReplicatedStorage/Shared/Characters")
local Clocks = require("./Clocks")
local ComboChain = require("@game/ReplicatedStorage/Shared/Core/ComboChain")
local Config = require("@game/ReplicatedStorage/Shared/Config")
local Cooldowns = require("@game/ReplicatedStorage/Shared/Core/Cooldowns")
local FighterState = require("@game/ReplicatedStorage/Shared/Core/FighterState")
local MoveClass = require("@game/ReplicatedStorage/Shared/Core/MoveClass")
local Movement = require("./Movement")
local Own = require("./Own")
local Players = game:GetService("Players")
local Surroundings = require("./Surroundings")
local Types = require("@game/ReplicatedStorage/Shared/Types")
local Vitals = require("../Vitals")

-- Why: a key of Words.Refused. In: seconds; math.huge: waiting won't help.
export type No = { Why: string, In: number }

local Feel = Config.Feel
local FPS = Feel.FPS

local Refusals = {}

local function no(why: string, seconds: number?): No
	return { Why = why, In = seconds or math.huge }
end
Refusals.no = no

-- Stunned, on the floor, held, in a scene.
function Refusals.body(): No?
	if Own.Held then
		return no("Stunned")
	elseif Own.canAct() then
		return nil
	end
	return no("Stunned", FighterState.freeIn(Own.State, Own.time()))
end

-- A blow is known here a whole ping after it was struck: until then the move may still have hit.
function Refusals.mayHaveHit(cast: Own.Cast): boolean
	local late = Players.LocalPlayer:GetNetworkPing() * FPS
	return cast.HasHit or Own.castFrame() <= cast.Move.Startup + cast.Move.Active + late
end

-- The running move or dash. move: what wants to take its place.
function Refusals.busy(move: Types.Move, class: string): No?
	local cast, dash = Own.Cast, Own.Dash
	if dash then
		local left = Feel.Dash[dash.Kind].Frames - (Own.time() - dash.StartedAt) * FPS
		if dash.Kind == "Front" then -- it ends in a strike
			local strike = Characters.move((Own.Body :: any).Character.Id, "DashStrike")
			left += MoveClass.roomIn(move, class, strike, 1, true, 0)
		end
		return no("Busy", math.max(0, left) / FPS)
	elseif not cast then
		return nil
	end
	local frame = Own.castFrame()
	if
		MoveClass.chains(cast.Move, frame, cast.HasHit, class)
		or MoveClass.cutsIn(move, cast.Move, frame, cast.HasHit)
	then
		return nil
	end
	return no(
		"Busy",
		MoveClass.roomIn(move, class, cast.Move, frame, Refusals.mayHaveHit(cast), cast.Extra + cast.Longer) / FPS
	)
end

function Refusals.cooldown(key: string, class: string?): No?
	local now = Own.time()
	local left = Cooldowns.remaining(Own.Cooldowns, key, now)
	if class == "M1" and ComboChain.isLocked(Own.Chain, now) then
		left = math.max(left, Own.Chain.stringLockedUntil - now)
	end
	return if left > 0 then no("Cooldown", left) else nil
end

-- What G would say. The server opens it; nothing of it starts here.
function Refusals.awaken(): No?
	local body = Own.Body
	if not body then
		return no("Locked")
	end
	local meter, character = Vitals.read().Awaken, body.Character
	if meter.Awake then
		if not (character.Domain or character.Ultimate) then
			return no("NoDomain")
		elseif not meter.DomainReady then
			return no("DomainUsed")
		end
	elseif not meter.Ready then
		return no("Meter")
	end
	local cast = Own.Cast
	if cast and not meter.Awake and MoveClass.yieldsToAwakening(cast.MoveId) then
		cast = nil
	end
	return Refusals.body()
		or (if cast then Refusals.busy(cast.Move, "Domain") else nil)
		or (if Movement.isAirborne() then Refusals.airborne() else nil)
end

-- In the air: until the feet are down again, if nothing happens.
function Refusals.airborne(): No
	local root = (Own.Body :: any).Root :: BasePart
	local floor = Surroundings.floorUnder(root.Position)
	if not floor then
		return no("Airborne")
	end
	local high = math.max(0, root.Position.Y - root.Size.Y / 2 - (Own.Body :: any).Humanoid.HipHeight - floor)
	local up, pull = root.AssemblyLinearVelocity.Y, workspace.Gravity
	return no(
		"Airborne",
		(up + math.sqrt(up * up + 2 * pull * high)) / pull / math.max(Clocks.rate((Own.Body :: any).Id), 0.1)
	)
end

return Refusals
