--!strict
--[[
	Fx: the shared effects. Everything is pooled, follows the look in docs/v3/ART.md, section 5, and
	scales itself down by distance, crowd and device. Characters combine these and add their own shapes, made with
	Pool (parts), Ink (flat shapes), Paper (things that fall) and Timeline (one draw function for the time from 0 to 1).

	Colours are Color3. Every function returns at once; those that return a function can be ended early with it.
	A CFrame `at` points with its LookVector where the blow, the ring or the squares go. For a ring on the floor: Fx.down(p).
]]

local Badges = require("./Badges")
local Floor = require("./Floor")
local Ghosts = require("./Ghosts")
local Screen = require("./Screen")
local Strokes = require("./Strokes")

return {
	-- Hits
	impact = Strokes.impact, -- (at, weight, color): the whole stack: star, lines, ring, paper, dust, cracks
	blocked = Strokes.blocked, -- (at, color?)
	star = Strokes.star, -- (point, size, color?)
	streaks = Strokes.streaks, -- (at, count, length, color)
	crescent = Strokes.crescent, -- (at, radius, from, to, width, seconds, color, core?, delay?) -> stop
	ring = Strokes.ring, -- (at, size, seconds, color)
	squares = Strokes.squares, -- (at, count, speed, color): paper squares, our sparks
	debris = Strokes.debris, -- (point, count, speed, color?): chips, in the colour of the floor if none is given

	-- Floor
	crack = Floor.crack, -- (point, radius, seconds?)
	dust = Floor.dust, -- (point, size)
	square = Floor.square, -- (at, size, seconds, color, { Depth, Danger, Hold }?) -> stop
	arrow = Floor.arrow, -- (from, to, width, seconds, color) -> stop
	down = function(at: Vector3): CFrame
		return CFrame.lookAlong(at, -Vector3.yAxis, Vector3.zAxis)
	end,

	-- Bodies
	afterimage = Ghosts.afterimage, -- (body, color, seconds?)
	struck = Ghosts.struck, -- (body): white for a moment
	trail = Ghosts.trail, -- (part, from, to, color, seconds, maid)
	badge = Badges.show, -- (body, id): Config.Art.Badges

	-- Whole screen
	flash = Screen.flash, -- (color, strength, seconds): obeys the Flashes setting
	speedLines = Screen.speedLines, -- (strength, seconds)
	tint = Screen.tint, -- (reason, properties?, fadeSeconds?): nil ends it
}
