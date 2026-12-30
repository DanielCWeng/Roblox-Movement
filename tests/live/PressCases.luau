--[[
	PressCases: the moments in which a press can go wrong. For each: what happens before it (the bench is fresh, see
	Presses.fresh), what goes on during it, and what may be expected.

	Works: the press has to do something; "not now" would be wrong. Taken: a scene of somebody else may end it.
	Why: what stands in its way, for the table. Kits: "Normal", "Awake" or both. Buttons: all unless said otherwise.
]]

local FRAME = 1 / 60
local EARLY = 8 -- frames: well inside of what is kept

export type Case = {
	Name: string,
	Kits: { string }?,
	Buttons: { string }?,
	Distance: number?,
	Works: boolean?,
	Taken: boolean?,
	Kept: boolean?, -- only after a wait in the buffer; a tap on the block isn't buffered
	Whole: boolean?, -- does the same damage as on open ground
	Why: string?,
	Presses: number?,
	Every: number?,
	Least: number?,
	Before: ((bench: any, button: string) -> boolean?)?, -- false: this can't be set up for this button
	Meanwhile: ((bench: any, frame: number) -> ())?, -- frames since the press
}

local SKILLS = { "Skill1", "Skill2", "Skill3", "Skill4", "Special" }
local BOTH = { "Normal", "Awake" }

local function skillAt(bench: any, button: string): string?
	local index = tonumber(string.match(button, "^Skill(%d)$"))
	return if index then bench.me.Slots[index] elseif button == "Special" then bench.me.Special else nil
end

-- An awakening of their own, up to so many frames before (or after, if negative) their hands are free again.
local function ownScene(length: string, early: number): (any) -> boolean
	return function(bench)
		bench:fillMeter()
		bench.scenes = length
		bench:tap("Awaken")
		if not bench:till(function()
			return bench.m.Player.isPlaying()
		end, 1.5) then
			return false
		end
		local timing = bench.me.Character.Scenes.Awakening
		local began = bench.stage:now()
		local lasts = if length == "Full" then timing.Full else timing.Short
		local marks = if length == "Full" then timing.Marks else timing.ShortMarks
		local back = marks.Return or lasts - bench.s.Config.Feel.Camera.SceneBlendSeconds
		-- The scene began on the server when the button got there.
		bench.stage:advance(math.max(0, began + back - bench.lag - bench.stage:now() - 20 * FRAME))
		if early > 0 then
			local moment = bench:sceneEnds() - early * FRAME
			return bench:till(function()
				return bench.stage:now() + FRAME >= moment
			end, 1)
		end
		return bench:till(function()
			return not bench.m.Camera.isTaken()
		end, 2)
	end
end

-- A scene of somebody else that takes the player along, without anybody being knocked out.
local function theirScene(bench: any)
	bench:run(function()
		bench.s.Scenes.play(
			"Gotham",
			"Finisher",
			{ bench.foe, bench.me },
			bench.s.Fighters.feet(bench.foe),
			{ Short = true }
		)
	end)
end

local Cases: { Case } = {
	{ Name = "on the ground", Kits = BOTH, Works = true },
	{ Name = "nobody near", Kits = BOTH, Distance = 70 },
	{
		Name = "in the air",
		Kits = BOTH,
		Before = function(bench)
			bench:tap("Jump", 12)
			bench:frames(13)
			return nil
		end,
	},
	{
		Name = "in a dash",
		Kits = BOTH,
		Before = function(bench)
			bench:key("D")
			bench:tap("Dash")
			bench:frames(9)
			return nil
		end,
	},
	{
		Name = "just hit",
		Kits = { "Normal" },
		Before = function(bench)
			bench:strikeMe()
			return bench:till(function()
				return bench:framesOfStun() > 0
			end, 1)
		end,
	},
	{
		Name = "stun ends in 8 frames",
		Kits = { "Normal" },
		Works = true,
		Kept = true,
		Before = function(bench)
			bench:strikeMe({ Damage = 3, Stun = 30, Stop = 0 })
			bench:till(function()
				return bench:framesOfStun() > 0
			end, 1)
			return bench:till(function()
				return bench:framesOfStun() <= EARLY + 1
			end, 1)
		end,
	},
	{
		Name = "punch ends in 8 frames",
		Kits = BOTH,
		Works = true,
		Kept = true,
		Before = function(bench)
			bench:tap("M1")
			bench:frames(4)
			return bench:till(function()
				return bench:framesOfCast() <= EARLY + 1
			end, 1)
		end,
	},
	{
		Name = "punch ends in 11 frames",
		Kits = { "Normal" },
		Works = true,
		Kept = true,
		Before = function(bench)
			bench:tap("M1")
			bench:frames(4)
			return bench:till(function()
				return bench:framesOfCast() <= 12
			end, 1)
		end,
	},
	{
		Name = "in the first punch",
		Kits = { "Normal" },
		Before = function(bench)
			bench:tap("M1")
			bench:frames(6)
			return nil
		end,
	},
	{
		Name = "skill 1 ends in 8 frames",
		Kits = BOTH,
		Works = true,
		Kept = true,
		Before = function(bench, button)
			if button == "Skill1" then
				return false
			end
			bench:tap("Skill1")
			bench:frames(5)
			return bench:till(function()
				local left = bench:framesOfCast()
				return bench.m.Own.Cast ~= nil and left <= EARLY + 1
			end, 3)
		end,
	},
	{
		Name = "in skill 1",
		Kits = BOTH,
		Before = function(bench)
			bench:tap("Skill1")
			bench:frames(10)
			return nil
		end,
	},
	{
		Name = "cooldown for long",
		Kits = { "Normal" },
		Buttons = SKILLS,
		Why = "cooldown",
		Before = function(bench, button)
			bench:run(function()
				bench.s.Moves.cooldown(bench.me, skillAt(bench, button), 6)
			end)
			bench.stage:advance(0.1 + 2 * bench.lag)
			return nil
		end,
	},
	{
		Name = "cooldown ends in 8 frames",
		Kits = { "Normal" },
		Buttons = SKILLS,
		Works = true,
		Before = function(bench, button)
			local seconds = 0.3 + 2 * bench.lag
			bench:run(function()
				bench.s.Moves.cooldown(bench.me, skillAt(bench, button), seconds)
			end)
			bench.stage:advance(seconds - (EARLY + 1) * FRAME)
			return nil
		end,
	},
	{
		Name = "hit during it",
		Kits = { "Normal" },
		Meanwhile = function(bench, frame)
			if frame == 6 + math.round(bench.lag * 60) then
				bench:strikeMe()
			end
		end,
	},
	{
		Name = "behind the block",
		Kits = { "Normal" },
		Works = true,
		Buttons = { "M1", "Skill1", "Skill2", "Skill3", "Skill4", "Dash" },
		Before = function(bench)
			bench:hold("Block")
			bench:frames(20)
			return nil
		end,
	},
	{
		Name = "on the floor",
		Kits = { "Normal" },
		Before = function(bench)
			bench:run(function()
				bench.s.Ragdoll.start(bench.me, 70, false)
			end)
			bench.stage:advance(0.2 + 2 * bench.lag)
			return nil
		end,
	},
	{
		Name = "hammering, 5 times",
		Kits = BOTH,
		Works = true,
		Presses = 5,
		Every = 5,
		Before = function(bench)
			bench:tap("M1")
			bench:frames(4)
			return bench:till(function()
				return bench:framesOfCast() <= 18
			end, 1)
		end,
	},
	{
		Name = "8 frames before the own scene ends",
		Kits = { "Normal" },
		Works = true,
		Before = ownScene("Short", EARLY),
	},
	{ Name = "the camera is back", Kits = { "Normal" }, Works = true, Before = ownScene("Short", 0) },
	{
		Name = "the camera is back after the full scene",
		Kits = { "Normal" },
		Buttons = { "M1", "Skill1", "Dash" },
		Works = true,
		Before = ownScene("Full", 0),
	},
	{
		Name = "just before somebody's scene",
		Kits = { "Normal" },
		Taken = true,
		Before = function(bench)
			theirScene(bench)
			return nil
		end,
	},
	{
		Name = "somebody's scene during it",
		Kits = { "Normal" },
		Taken = true,
		Meanwhile = function(bench, frame)
			if frame == 6 then
				theirScene(bench)
			end
		end,
	},
	{
		Name = "somebody's scene is over",
		Kits = { "Normal" },
		Works = true,
		Before = function(bench)
			bench.scenes = "Short"
			theirScene(bench)
			bench:till(function()
				return bench.m.Camera.isTaken()
			end, 1)
			return bench:till(function()
				return not bench.m.Camera.isTaken()
			end, 9)
		end,
	},
	{
		Name = "its own cut",
		Kits = { "Awake" },
		Buttons = { "Skill1", "Skill2", "Skill3", "Skill4" },
		Works = true,
		Whole = true,
		Before = function(bench, button)
			bench.scenes = "Full"
			return bench.me.Character.Moves[skillAt(bench, button)].Cut == true
		end,
	},
	{
		Name = "a parry's cut is over",
		Kits = { "Normal" },
		Works = true,
		Buttons = { "M1", "Skill1", "Skill2", "Dash", "Block" },
		Before = function(bench)
			bench.scenes = "Full"
			bench:hold("Block")
			bench.stage:advance(2 * FRAME + bench.lag)
			bench:strikeMe({ Damage = 3, Stun = 24, Stop = 6 })
			bench:release("Block")
			if not bench:till(function()
				return bench.m.Camera.isTaken()
			end, 0.6) then
				return false
			end
			return bench:till(function()
				return not bench.m.Camera.isTaken()
			end, 4)
		end,
	},
	{
		Name = "the awakening ends",
		Kits = { "Awake" },
		Buttons = SKILLS,
		Works = true,
		Before = function(bench)
			-- The new buttons are still on their way to the screen.
			bench:run(function()
				bench.s.Awakenings.stop(bench.me)
			end)
			return nil
		end,
	},
	{
		Name = "the awakening ends in 3 frames",
		Kits = { "Awake" },
		Buttons = SKILLS,
		Works = true,
		Meanwhile = function(bench, frame)
			if frame == 3 then
				bench:run(function()
					bench.s.Awakenings.stop(bench.me)
				end)
			end
		end,
	},
	{
		Name = "the awakening runs out during it",
		Kits = { "Awake" },
		Buttons = SKILLS,
		Works = true,
		Whole = true,
		Meanwhile = function(bench, frame)
			if frame == 10 + math.round(bench.lag * 60) then
				bench:run(function()
					bench.me.Eval.awakenedUntil = bench.s.Fighters.time(bench.me)
				end)
			end
		end,
	},
	{
		Name = "full meter",
		Kits = { "Normal" },
		Buttons = { "Awaken" },
		Works = true,
		Before = function(bench)
			bench:fillMeter()
			return nil
		end,
	},
	{
		Name = "full meter, in the air",
		Kits = { "Normal" },
		Buttons = { "Awaken" },
		Before = function(bench)
			bench:fillMeter()
			bench:tap("Jump", 12)
			bench:frames(13)
			return nil
		end,
	},
	{
		Name = "full meter, 6 frames before landing",
		Kits = { "Normal" },
		Buttons = { "Awaken" },
		Works = true,
		Before = function(bench)
			bench:fillMeter()
			bench:tap("Jump", 12)
			bench:frames(12)
			return bench:till(function()
				local body = bench.m.Own.Body
				return body.Root.AssemblyLinearVelocity.Y < 0 and body.Root.Position.Y - 3 < 4.5
			end, 1)
		end,
	},
	{
		Name = "full meter, punch ends in 8 frames",
		Kits = { "Normal" },
		Buttons = { "Awaken" },
		Works = true,
		Before = function(bench)
			bench:fillMeter()
			bench:tap("M1")
			bench:frames(4)
			return bench:till(function()
				return bench:framesOfCast() <= EARLY + 1
			end, 1)
		end,
	},
	{
		Name = "the domain is used up",
		Kits = { "Awake" },
		Buttons = { "Awaken" },
		Before = function(bench)
			bench:run(function()
				bench.me.Eval.domainsOpened = 1
				bench.s.Awakenings.tell(bench.me)
			end)
			bench.stage:advance(0.1 + 2 * bench.lag)
			return nil
		end,
	},
	{
		Name = "pinned",
		Kits = { "Normal" },
		Buttons = { "Dash" },
		Before = function(bench)
			bench:run(function()
				bench.s.Statuses.give(bench.me, "Pinned")
			end)
			bench.stage:advance(0.1 + 2 * bench.lag)
			return nil
		end,
	},
	{
		Name = "in Zugzwang",
		Kits = { "Normal" },
		Buttons = { "M1", "Skill1", "Dash" },
		Before = function(bench)
			bench:run(function()
				bench.s.Statuses.give(bench.me, "Zugzwang")
			end)
			bench.stage:advance(0.1 + 2 * bench.lag)
			return nil
		end,
	},
	{
		Name = "about to misfire",
		Kits = { "Normal" },
		Buttons = { "Skill1", "Skill2" },
		Before = function(bench)
			bench:run(function()
				bench.s.Statuses.give(bench.me, "Misfire")
			end)
			bench.stage:advance(0.1 + 2 * bench.lag)
			return nil
		end,
	},
	{
		Name = "traded off",
		Kits = { "Normal" },
		Buttons = { "Skill1", "Skill3" },
		Before = function(bench, button)
			bench:run(function()
				bench.s.Statuses.give(bench.me, "Traded", nil, { skillAt(bench, button) })
			end)
			bench.stage:advance(0.1 + 2 * bench.lag)
			return nil
		end,
	},
}

return Cases
