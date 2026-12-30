--!strict
--[[
	DashChoice: which dash a press of the dash button is. The client starts it at once, the server checks it with the same
	rules, so that both always mean the same one. Owner: CORE_FEEL. Pure module; flat vectors are x and z.
]]

local DashCurve = require("./DashCurve")
local Feel = require("../Config/Feel")

local Dash = Feel.Dash

local DashChoice = {}

export type Situation = {
	StickX: number,
	StickZ: number, -- in the world, zero when nothing is held
	LookX: number,
	LookZ: number, -- the camera, flat, length 1
	SideReady: boolean, -- side and back share a cooldown
	FrontReady: boolean,
	ChaseReady: boolean,
	Runner: boolean, -- somebody in front runs away
}

-- The kind and its flat direction. nil: nothing is ready; the kind it would have been comes second.
function DashChoice.choose(s: Situation): (string?, number, number, string)
	local forward = s.StickX * s.LookX + s.StickZ * s.LookZ
	local right = -s.StickX * s.LookZ + s.StickZ * s.LookX
	local held = math.sqrt(s.StickX * s.StickX + s.StickZ * s.StickZ)
	local kind = DashCurve.kind(forward, right, Dash.FrontConeDegrees, Dash.NoDirection)
	local x, z = s.LookX, s.LookZ
	if held >= 0.1 then
		x, z = s.StickX / held, s.StickZ / held
	end
	if kind == "Front" then
		if s.FrontReady then
			return "Front", x, z, kind
		elseif s.ChaseReady and s.Runner then
			return "Chase", x, z, kind
		end
		return nil, x, z, kind
	end
	return if s.SideReady then kind else nil, x, z, kind
end

-- The cooldown a dash uses up.
function DashChoice.cooldown(kind: string): string
	return if kind == "Front" then "FrontDash" elseif kind == "Chase" then "ChaseDash" else "Dash"
end

return DashChoice
