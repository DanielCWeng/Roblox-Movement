--!strict
--[[
	Swings: the arcs that punches leave in the air. A ribbon on the hand is hidden by the body of whoever punches, and that is
	where their camera is; an arc as wide as the punch reaches can be seen past them.
]]

local ClientTypes = require("../ClientTypes")
local Fx = require("../Fx/Fx")
local Pool = require("../Fx/Pool")

type Cue = ClientTypes.Cue

export type Style = {
	Color: Color3,
	Core: Color3?, -- a light line inside the wide ones
	Awake: Color3?, -- a second, thinner arc outside while awakened
	Radius: number, -- studs
	Width: number,
	Seconds: number,
	Keep: number?, -- share of its opacity that View/ClearView leaves it; for thin ones that are the whole picture of a character
}
-- Up, Side: studs from the middle of the body. Roll: degrees the plane is turned round the way they look; 90 = upright.
-- From, To: Fx.crescent. The rest: instead of the style's, for this one.
export type Cut = {
	Up: number,
	Side: number?,
	Roll: number,
	From: number,
	To: number,
	Radius: number?,
	Width: number?,
	Seconds: number?,
}

local OTHERS = 0.6 -- of the width for everybody else: they stand beside it, where it would hide the two fighters
local LEAD = 2 -- frames before the contact at which an arc can be seen
local LEAN = -18 -- degrees the far side lies lower: the camera looks onto the arc, not along its edge
local BEHIND = 0.6 -- studs from the middle of the body to the middle of the turn
local OUTER = { Radius = 1.18, Width = 0.6, Seconds = 1.2, Up = 0.35, Delay = 0.03 } -- the awakened one, next to the first

local Swings = {}

-- The plane of a cut: its y is the axis that is turned about, -z is straight ahead.
function Swings.plane(root: CFrame, cut: Cut): CFrame
	return root
		* CFrame.new(cut.Side or 0, cut.Up, BEHIND)
		* CFrame.Angles(math.rad(LEAN), 0, 0)
		* CFrame.Angles(0, 0, math.rad(cut.Roll))
end

local function draw(cue: Cue, style: Style, cuts: { Cut })
	local root = cue.Body.Root.CFrame
	local awake = if cue.Body.Model:GetAttribute("Awake") then style.Awake else nil
	for _, c in cuts do
		local at = Swings.plane(root, c)
		local radius, seconds = c.Radius or style.Radius, c.Seconds or style.Seconds
		local width = (c.Width or style.Width) * (if cue.Body.IsLocal then 1 else OTHERS)
		Fx.crescent(at, radius, c.From, c.To, width, seconds, style.Color, style.Core)
		if awake then
			Fx.crescent(
				at * CFrame.new(0, OUTER.Up, 0),
				radius * OUTER.Radius,
				c.From,
				c.To,
				width * OUTER.Width,
				seconds * OUTER.Seconds,
				awake,
				nil,
				OUTER.Delay
			)
		end
	end
end

-- In front of the body, now.
function Swings.cut(cue: Cue, style: Style, cuts: { Cut })
	Pool.keeping(style.Keep or 0, function()
		draw(cue, style, cuts)
	end)
end

-- The same as an effect of a move: just before its contact.
function Swings.strike(style: Style, ...: Cut): ClientTypes.Effect
	local cuts = { ... }
	return function(cue)
		cue:Wait(math.max(0, (if cue.Move then cue.Move.Startup else 10) - LEAD))
		Swings.cut(cue, style, cuts)
	end
end

-- Several effects of the same move at the same time.
function Swings.with(...: ClientTypes.Effect): ClientTypes.Effect
	local effects = { ... }
	return function(cue)
		for i = 2, #effects do
			task.spawn(effects[i], cue)
		end
		effects[1](cue)
	end
end

return Swings
