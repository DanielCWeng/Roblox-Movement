--[[
	Dash: side/back/front dashes (and the dummy's long dash). The player's client moves its own character;
	the server moves the dummy. I-frames come from the move data (see MoveRunner).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local Combat = script.Parent.Parent.Combat
local Physics = require(Combat.Physics)

local Dash = { Kind = "Dash" }

local function direction(inst: any): Vector3
	local f = inst.fighter
	local args = inst.args
	if args.Dir then
		return args.Dir
	end
	local look = f:look()
	local right = look:Cross(Vector3.yAxis)
	local t = args.DashType or inst.move.Params.DashType
	if t == "Back" then
		return -look
	elseif t == "Side" then
		return right * (args.Side or 1)
	end
	return look
end

function Dash.onStart(inst: any, _now: number)
	local p = inst.move.Params
	local seconds = inst.move.Active / Config.FPS
	inst.data.dir = direction(inst)
	Physics.dash(inst.fighter, inst.data.dir, p.Distance, seconds)
end

function Dash.startArgs(inst: any): any
	return {
		DashType = inst.args.DashType or inst.move.Params.DashType,
		Side = inst.args.Side or 0,
		Dir = inst.data.dir,
		Distance = inst.move.Params.Distance,
	}
end

return Dash
