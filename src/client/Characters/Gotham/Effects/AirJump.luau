--!strict
-- The rook under his foot: it is there, it is stamped on, it goes down turning over and breaks on whatever is below.

local ClientTypes = require("../../../ClientTypes")
local Fx = require("../../../Fx/Fx")
local Paper = require("../../../Fx/Paper")
local Rook = require("../Rook")
local Sounds = require("../../../Sound/Sounds")
local Timeline = require("../../../Fx/Timeline")

local HEIGHT = 3.1
local STANDS = 0.09 -- seconds under his foot before it goes
local SECONDS = 0.75
local KICK, GRAVITY, TURNS = 9, 110, 8 -- studs per second down, and what follows; radians per second

local function airJump(cue: ClientTypes.Cue)
	local feet = cue.At.Position
	Fx.ring(Fx.down(feet), 5.5, 0.2, Rook.Light)
	if cue.Detail < 0.3 then
		return
	end
	local rook = Rook.make(HEIGHT)
	local foot = cue.At * CFrame.new(0, -HEIGHT, 0)
	local floor = Paper.floor(feet) or -math.huge
	local over: (() -> ())?
	local last = foot.Position
	over = Timeline.add(SECONDS, function(t)
		local since = math.max(0, t * SECONDS - STANDS)
		local down = KICK * since + GRAVITY * since * since / 2
		-- It turns about its middle, away from him.
		local at = foot * CFrame.new(0, HEIGHT / 2 - down, since * 5) * CFrame.Angles(since * TURNS, 0, since * 2)
		last = at.Position
		rook:PivotTo(at * CFrame.new(0, -HEIGHT / 2, 0))
		if over and last.Y - HEIGHT * 0.3 < floor then
			over()
		end
	end, function()
		rook:Destroy()
		Fx.debris(last, 5, 16, Rook.Brass)
		Fx.squares(CFrame.lookAlong(last, Vector3.yAxis), 6, 13, Rook.Light)
		Sounds.play("RookBreaks", last, { Character = "Gotham", Volume = 0.35, Pitch = 1.5 })
	end)
end

return { AirJump = airJump }
